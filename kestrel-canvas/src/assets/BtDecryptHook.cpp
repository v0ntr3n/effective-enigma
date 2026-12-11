#include "BtDecryptHook.h"
#include "KestrelAssetPak.h"
#define BCDEC_IMPLEMENTATION
#include "bcdec.h"

#include "common/KestrelBinaryReader.h"
#include "common/KestrelCrypto.h"
#include "common/KestrelUtf8.h"

#include <algorithm>
#include <atomic>
#include <cctype>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_set>
#include <vector>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <sys/stat.h>
#endif

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#endif

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "diagnostics/CrashAndTelemetry.h"
#endif

namespace gclient::assets {

namespace {

using gclient::common::endsWithAsciiCI;
using gclient::common::readLE;
using gclient::common::startsWithAsciiCI;
using gclient::common::stripTrailingSlashes;
using gclient::common::toForwardSlash;

#if defined(__has_include)
#if __has_include("07_bt_decrypt_keys.inc")
#include "07_bt_decrypt_keys.inc"
#endif
#elif defined(GCLIENT_USE_BT_DECRYPT_KEYS_INC)
#include "07_bt_decrypt_keys.inc"
#endif

#if !defined(GCLIENT_BT_DECRYPT_KEYS_DEFINED)
#define GCLIENT_BT_DECRYPT_KEYS_DEFINED 0
static const BtKeyEntry kBtDefaultKeyTables[kBtKeyTableCount] = {};
#endif

std::mutex                            g_runtimeKeyTablesMutex;
std::vector<uint8_t>                  g_runtimeKeyStorage[kBtKeyTableCount];
BtKeyEntry                            g_runtimeKeyTables[kBtKeyTableCount] = {};
std::atomic<bool>                     g_warnedMissingKeys{false};
std::atomic<uint64_t>                 g_assetLookupEpoch{1};
std::atomic<StartupKeepaliveCallback> g_startupKeepaliveCallback{nullptr};
std::mutex                            g_mountedAssetPaksMutex;
std::vector<std::shared_ptr<gclient::pak::KestrelAssetPak>> g_mountedAssetPaks;
std::atomic<bool>                     g_bc7GpuPassthrough{false};
std::atomic<uint64_t>                 g_bcdecMainThreadCount{0};
std::atomic<uint64_t>                 g_bcdecWorkerThreadCount{0};
std::atomic<bool>                     g_renderThreadIdSet{false};
std::thread::id                       g_renderThreadId{};

// Decode BC7 DX10 .dds blobs on-the-fly into uncompressed PVRv3 RGBA8888 (premultiplied alpha).
// DXT1/DXT5 pass straight through untouched; when GPU BPTC/BC7 passthrough is enabled, BC7 also
// bypasses CPU decode completely. Large CPU-fallback atlases decode in parallel row stripes.
void TranscodeBc7DdsToPvr3IfNeeded(std::vector<uint8_t>& bytes) {
    if (bytes.size() < 148 || std::memcmp(bytes.data(), "DDS ", 4) != 0) return;

    const uint32_t height     = readLE<uint32_t>(bytes.data() + 12);
    const uint32_t width      = readLE<uint32_t>(bytes.data() + 16);
    const uint32_t fourCC     = readLE<uint32_t>(bytes.data() + 84);
    const uint32_t dxgiFormat = readLE<uint32_t>(bytes.data() + 128);
    if (fourCC != 0x30315844u || (dxgiFormat != 98u && dxgiFormat != 99u)) return;
    if (g_bc7GpuPassthrough.load(std::memory_order_acquire)) return;
    if (width == 0 || height == 0 || width > 16384u || height > 16384u) return;

    const uint32_t blocksX = (width + 3u) / 4u;
    const uint32_t blocksY = (height + 3u) / 4u;
    if (bytes.size() < 148u + static_cast<size_t>(blocksX) * blocksY * BCDEC_BC7_BLOCK_SIZE) return;

    if (g_renderThreadIdSet.load(std::memory_order_acquire) && std::this_thread::get_id() == g_renderThreadId) {
        g_bcdecMainThreadCount.fetch_add(1u, std::memory_order_relaxed);
    } else {
        g_bcdecWorkerThreadCount.fetch_add(1u, std::memory_order_relaxed);
    }

#pragma pack(push, 1)
    struct Pvr3Hdr {
        uint32_t version, flags;
        uint64_t pixelFormat;
        uint32_t colorSpace, channelType, height, width, depth;
        uint32_t numberOfSurfaces, numberOfFaces, numberOfMipmaps, metadataLength;
    };
#pragma pack(pop)
    static_assert(sizeof(Pvr3Hdr) == 52);

    const size_t pixelBytes = static_cast<size_t>(width) * height * 4u;
    std::vector<uint8_t> out(sizeof(Pvr3Hdr) + pixelBytes);

    const Pvr3Hdr hdr{0x03525650u, 0x02u, 0x0808080861626772ULL, 0u, 0u, height, width, 1u, 1u, 1u, 1u, 0u};
    std::memcpy(out.data(), &hdr, sizeof(hdr));

    const uint8_t* srcBlocks = bytes.data() + 148u;
    uint8_t*       dstPixels = out.data() + sizeof(Pvr3Hdr);
    const int      dstPitch  = static_cast<int>(width * 4u);

    auto decodeRows = [&](uint32_t yBegin, uint32_t yEnd) {
        for (uint32_t by = yBegin; by < yEnd; ++by) {
            for (uint32_t bx = 0; bx < blocksX; ++bx) {
                const uint8_t* blk = srcBlocks + (static_cast<size_t>(by) * blocksX + bx) * BCDEC_BC7_BLOCK_SIZE;
                if ((bx + 1u) * 4u <= width && (by + 1u) * 4u <= height) {
                    bcdec_bc7(blk, dstPixels + (static_cast<size_t>(by * 4u) * width + bx * 4u) * 4u, dstPitch);
                } else {
                    uint8_t tmp[64];
                    bcdec_bc7(blk, tmp, 16);
                    const uint32_t maxY = std::min(4u, height - by * 4u);
                    const uint32_t maxX = std::min(4u, width - bx * 4u);
                    for (uint32_t py = 0; py < maxY; ++py) {
                        std::memcpy(dstPixels + (static_cast<size_t>(by * 4u + py) * width + bx * 4u) * 4u,
                                    tmp + py * 16u, maxX * 4u);
                    }
                }
            }
            const uint32_t pxYStart = by * 4u;
            const uint32_t pxYEnd   = std::min(height, pxYStart + 4u);
            for (uint32_t py = pxYStart; py < pxYEnd; ++py) {
                uint8_t* row = dstPixels + static_cast<size_t>(py) * width * 4u;
                for (uint32_t px = 0; px < width; ++px) {
                    uint8_t* p = row + static_cast<size_t>(px) * 4u;
                    const uint32_t a = p[3];
                    if (a == 0u) {
                        p[0] = p[1] = p[2] = 0u;
                    } else if (a < 255u) {
                        p[0] = static_cast<uint8_t>((p[0] * a + 127u) / 255u);
                        p[1] = static_cast<uint8_t>((p[1] * a + 127u) / 255u);
                        p[2] = static_cast<uint8_t>((p[2] * a + 127u) / 255u);
                    }
                }
            }
        }
    };

    const unsigned hwThreads = std::min(4u, std::max(1u, std::thread::hardware_concurrency()));
    if (blocksY >= 64u && hwThreads > 1u) {
        std::vector<std::thread> workers;
        workers.reserve(hwThreads - 1u);
        const uint32_t stripe = (blocksY + hwThreads - 1u) / hwThreads;
        for (unsigned t = 1u; t < hwThreads; ++t) {
            const uint32_t y0 = t * stripe;
            if (y0 >= blocksY) break;
            const uint32_t y1 = std::min(blocksY, y0 + stripe);
            workers.emplace_back([&, y0, y1]() { decodeRows(y0, y1); });
        }
        decodeRows(0u, std::min(blocksY, stripe));
        for (auto& w : workers) w.join();
    } else {
        decodeRows(0u, blocksY);
    }
    bytes.swap(out);
}

[[maybe_unused]] bool FindInMountedPaks(std::string_view key,
                                        std::vector<uint8_t>* outBytes = nullptr,
                                        std::string* outCanonicalPath = nullptr) {
    std::vector<std::shared_ptr<gclient::pak::KestrelAssetPak>> paks;
    {
        std::lock_guard<std::mutex> lock(g_mountedAssetPaksMutex);
        if (g_mountedAssetPaks.empty()) return false;
        paks = g_mountedAssetPaks;
    }
    for (const auto& pak : paks) {
        if (!pak || !pak->isOpen()) continue;
        if (outBytes) {
            if (pak->readBytes(key, *outBytes)) {
                TranscodeBc7DdsToPvr3IfNeeded(*outBytes);
                return true;
            }
        } else {
            gclient::pak::PakEntryView view{};
            if (pak->find(key, view)) {
                if (outCanonicalPath && !view.path.empty()) {
                    outCanonicalPath->assign(view.path.data(), view.path.size());
                }
                return true;
            }
        }
    }
    return false;
}

[[maybe_unused]] bool IsPakVirtualPath(std::string_view p) noexcept {
    return startsWithAsciiCI(p, gclient::pak::kPakUriPrefix);
}

#if !defined(GCLIENT_STANDALONE_BUILD)
gclient::diagnostics::LogLevel ParseLogLevel(const char* level) {
    if (!level) return gclient::diagnostics::LogLevel::Info;
    if (std::strcmp(level, "ERROR") == 0) return gclient::diagnostics::LogLevel::Error;
    if (std::strcmp(level, "WARN") == 0)  return gclient::diagnostics::LogLevel::Warn;
    if (std::strcmp(level, "DEBUG") == 0) return gclient::diagnostics::LogLevel::Debug;
    if (std::strcmp(level, "TRACE") == 0) return gclient::diagnostics::LogLevel::Trace;
    if (std::strcmp(level, "FATAL") == 0) return gclient::diagnostics::LogLevel::Fatal;
    return gclient::diagnostics::LogLevel::Info;
}
#endif

void LogMessage(const char* level, const char* text) {
    const char* safeLevel = level ? level : "INFO";
    const char* safeText  = text ? text : "";
#if !defined(GCLIENT_STANDALONE_BUILD)
    gclient::diagnostics::CrashAndTelemetry::log(ParseLogLevel(safeLevel), "BtDecryptHook", "%s", safeText);
    cocos2d::CCLog("[BtDecryptHook][%s] %s", safeLevel, safeText);
#elif defined(GCLIENT_ENABLE_COCOS2DX)
    cocos2d::CCLog("[BtDecryptHook][%s] %s", safeLevel, safeText);
#else
    std::fprintf(stderr, "[BtDecryptHook][%s] %s\n", safeLevel, safeText);
#endif
#if defined(_WIN32) && defined(GCLIENT_STANDALONE_BUILD)
    const std::string dbg = std::string("[BtDecryptHook][") + safeLevel + "] " + safeText + "\n";
    OutputDebugStringA(dbg.c_str());
#endif
}

void WarnIfKeysMissingOnce() {
    if (g_warnedMissingKeys.load(std::memory_order_relaxed) || HasDecryptKeys()) return;
    bool expected = false;
    if (g_warnedMissingKeys.compare_exchange_strong(expected, true)) {
        LogMessage("WARN",
                   "07_bt_decrypt_keys.inc is not present and no runtime key tables are registered. "
                   "Encrypted assets with 0xFEFEFEFE headers will fail decryption until key tables are supplied.");
    }
}

BtKeyEntry ResolveKeyTable(uint8_t keyIndex) {
    if (keyIndex > kBtMaxKeyIndex) return {};
    {
        std::lock_guard<std::mutex> lock(g_runtimeKeyTablesMutex);
        if (g_runtimeKeyTables[keyIndex].data != nullptr && g_runtimeKeyTables[keyIndex].length > 0) {
            return g_runtimeKeyTables[keyIndex];
        }
    }
    return kBtDefaultKeyTables[keyIndex];
}

const char* StatusToString(DecryptStatus status) {
    switch (status) {
        case DecryptStatus::Ok:                    return "OK";
        case DecryptStatus::NotEncrypted:          return "NOT_ENCRYPTED";
        case DecryptStatus::InvalidBuffer:         return "INVALID_BUFFER";
        case DecryptStatus::TruncatedHeader:       return "TRUNCATED_HEADER";
        case DecryptStatus::PayloadLengthMismatch: return "PAYLOAD_LENGTH_MISMATCH";
        case DecryptStatus::UnsupportedAlgoIndex:  return "UNSUPPORTED_ALGO_INDEX";
        case DecryptStatus::InvalidKeyIndex:       return "INVALID_KEY_INDEX";
        case DecryptStatus::MissingKeyTable:       return "MISSING_KEY_TABLE";
        default:                                   return "UNKNOWN";
    }
}

} // namespace

uint64_t GetAssetLookupEpoch() noexcept { return g_assetLookupEpoch.load(std::memory_order_acquire); }
void BumpAssetLookupEpoch() noexcept { g_assetLookupEpoch.fetch_add(1, std::memory_order_acq_rel); }

void SetStartupKeepaliveCallback(StartupKeepaliveCallback callback) noexcept {
    g_startupKeepaliveCallback.store(callback, std::memory_order_release);
}

void PumpStartupKeepalive() noexcept {
    if (StartupKeepaliveCallback cb = g_startupKeepaliveCallback.load(std::memory_order_acquire)) cb();
}

bool HasDecryptKeys() {
    std::lock_guard<std::mutex> lock(g_runtimeKeyTablesMutex);
    for (size_t i = 0; i < kBtKeyTableCount; ++i) {
        if ((g_runtimeKeyTables[i].data != nullptr && g_runtimeKeyTables[i].length > 0) ||
            (kBtDefaultKeyTables[i].data != nullptr && kBtDefaultKeyTables[i].length > 0)) {
            return true;
        }
    }
    return false;
}

bool RegisterKeyTable(uint8_t keyIndex, const uint8_t* keyData, uint32_t keyLength) {
    if (keyIndex > kBtMaxKeyIndex || !keyData || keyLength == 0 || keyLength > kBtMaxKeyLength) return false;
    std::lock_guard<std::mutex> lock(g_runtimeKeyTablesMutex);
    g_runtimeKeyStorage[keyIndex].assign(keyData, keyData + keyLength);
    g_runtimeKeyTables[keyIndex].data   = g_runtimeKeyStorage[keyIndex].data();
    g_runtimeKeyTables[keyIndex].length = keyLength;
    return true;
}

bool IsBtEncryptedBuffer(const uint8_t* data, size_t size) {
    return data != nullptr && size >= kBtDecryptHeaderSize && readLE<uint32_t>(data) == kBtDecryptMagic;
}

void LogDecryptFailure(const DecryptResult& diag, const char* contextPath) {
    char buf[512];
    std::snprintf(buf, sizeof(buf),
                  "status=%s path=\"%s\" magic=0x%08X algo=%u keyIndex=%u headerPayload=%u actualPayload=%zu detail=\"%s\"",
                  StatusToString(diag.status), contextPath ? contextPath : "<memory>", diag.magic,
                  static_cast<unsigned>(diag.algoIndex), static_cast<unsigned>(diag.keyIndex),
                  diag.headerPayloadSize, diag.actualPayloadSize, diag.message.c_str());
    LogMessage("ERROR", buf);
}

uint32_t DecryptBasic(uint8_t* data, uint32_t totalSize, DecryptResult* outDiag) {
    DecryptResult diag;
    auto finish = [&](DecryptStatus st, const char* msg, uint32_t rc) -> uint32_t {
        diag.status = st; diag.message = msg;
        if (outDiag) *outDiag = diag;
        return rc;
    };

    if (!data) return finish(DecryptStatus::InvalidBuffer, "Null buffer passed to DecryptBasic", 3u);
    if (totalSize < kBtDecryptHeaderSize) {
        diag.actualPayloadSize = 0;
        return finish(DecryptStatus::TruncatedHeader, "Buffer smaller than 32-byte Game Client header", 3u);
    }

    diag.magic             = readLE<uint32_t>(data);
    diag.headerPayloadSize = readLE<uint32_t>(data + 4);
    diag.algoIndex         = data[8];
    diag.keyIndex          = data[9];

    if (diag.magic != kBtDecryptMagic) {
        return finish(DecryptStatus::NotEncrypted, "Missing 0xFEFEFEFE magic in DecryptBasic", 3u);
    }
    if (diag.algoIndex != 0 && diag.algoIndex != 1) {
        return finish(DecryptStatus::UnsupportedAlgoIndex, "Unsupported encryption algorithm index in DecryptBasic", 3u);
    }

    const uint32_t payloadLen = totalSize - static_cast<uint32_t>(kBtDecryptHeaderSize);
    diag.actualPayloadSize    = payloadLen;

    if (payloadLen != diag.headerPayloadSize) {
        return finish(DecryptStatus::PayloadLengthMismatch, "Header payload size does not match (totalSize - 32)", 3u);
    }
    if (diag.keyIndex > kBtMaxKeyIndex) {
        return finish(DecryptStatus::InvalidKeyIndex, "Key index out of range (expected 0..15)", 3u);
    }

    const BtKeyEntry key = ResolveKeyTable(diag.keyIndex);
    if (!key.data || key.length == 0) {
        WarnIfKeysMissingOnce();
        return finish(DecryptStatus::MissingKeyTable,
                      "Key table slot is empty (drop 07_bt_decrypt_keys.inc or register key)", 3u);
    }

    if (payloadLen > 0) {
        uint8_t*       payload = data + kBtDecryptHeaderSize;
        const uint32_t keyLen  = key.length;
        const uint32_t offset  = payloadLen % keyLen;
        for (uint32_t i = 0; i < payloadLen; i += 2) {
            payload[i] ^= key.data[(i + offset) % keyLen];
        }
    }
    return finish(DecryptStatus::Ok, "Decrypted successfully", 0u);
}

bool DecryptBuffer(uint8_t* data, size_t* size, const char* contextPath, DecryptResult* outDiag) {
    DecryptResult diag;
    auto fail = [&](DecryptStatus st, const char* msg, bool logErr) -> bool {
        diag.status = st; diag.message = msg;
        if (logErr) LogDecryptFailure(diag, contextPath);
        if (outDiag) *outDiag = diag;
        return false;
    };

    if (!data || !size) return fail(DecryptStatus::InvalidBuffer, "Null data or size pointer", true);
    if (*size < kBtDecryptHeaderSize) {
        diag.actualPayloadSize = *size;
        return fail(DecryptStatus::NotEncrypted, "Buffer shorter than 32-byte header; treating as plaintext", false);
    }

    diag.magic             = readLE<uint32_t>(data);
    diag.headerPayloadSize = readLE<uint32_t>(data + 4);
    diag.algoIndex         = data[8];
    diag.keyIndex          = data[9];
    diag.actualPayloadSize = *size - kBtDecryptHeaderSize;

    if (diag.magic != kBtDecryptMagic) {
        return fail(DecryptStatus::NotEncrypted, "No 0xFEFEFEFE header; plaintext asset", false);
    }
    if (diag.algoIndex != 0 && diag.algoIndex != 1) {
        return fail(DecryptStatus::UnsupportedAlgoIndex, "Unsupported encryption algorithm index in header[8]", true);
    }
    if (DecryptBasic(data, static_cast<uint32_t>(*size), &diag) != 0u) {
        LogDecryptFailure(diag, contextPath);
        if (outDiag) *outDiag = diag;
        return false;
    }

    const size_t payloadLen = *size - kBtDecryptHeaderSize;
    if (payloadLen > 0) std::memmove(data, data + kBtDecryptHeaderSize, payloadLen);
    data[payloadLen] = '\0';
    if constexpr (kBtDecryptHeaderSize > 1) std::memset(data + payloadLen + 1, 0, kBtDecryptHeaderSize - 1);
    *size = payloadLen;

    if (outDiag) *outDiag = diag;
    return true;
}

std::string NormalizeAssetPath(const std::string& rawPath) {
    if (rawPath.empty()) return {};
    const std::string unified = toForwardSlash(rawPath);

    std::string prefix;
    size_t      pos                  = 0;
    bool        isAbsolute           = false;
    size_t      minProtectedSegments = 0;

    if (unified.size() >= 2 && unified[0] == '/' && unified[1] == '/' &&
        (unified.size() == 2 || unified[2] != '/')) {
        prefix = "//"; pos = 2; isAbsolute = true; minProtectedSegments = 2;
    } else if (unified[0] == '/') {
        prefix = "/"; isAbsolute = true;
        while (pos < unified.size() && unified[pos] == '/') ++pos;
    } else if (unified.size() >= 2 && std::isalpha(static_cast<unsigned char>(unified[0])) && unified[1] == ':') {
        if (unified.size() >= 3 && unified[2] == '/') {
            prefix = unified.substr(0, 3); pos = 3; isAbsolute = true;
            while (pos < unified.size() && unified[pos] == '/') ++pos;
        } else {
            prefix = unified.substr(0, 2); pos = 2;
        }
    }

    const bool hadTrailingSlash = (pos < unified.size() && unified.back() == '/');
    std::vector<std::string> segments;
    while (pos < unified.size()) {
        while (pos < unified.size() && unified[pos] == '/') ++pos;
        if (pos >= unified.size()) break;

        const size_t nextSlash = unified.find('/', pos);
        const size_t segEnd    = (nextSlash == std::string::npos) ? unified.size() : nextSlash;
        std::string  seg       = unified.substr(pos, segEnd - pos);
        pos                    = segEnd;

        if (seg.empty() || seg == ".") continue;
        if (seg == "..") {
            if (segments.size() > minProtectedSegments && segments.back() != "..") segments.pop_back();
            else if (!isAbsolute) segments.push_back(std::move(seg));
        } else {
            segments.push_back(std::move(seg));
        }
    }

    if (segments.empty()) {
        if (!prefix.empty()) return prefix;
        return (unified == ".") ? std::string(".") : std::string();
    }

    std::string out = prefix;
    for (size_t i = 0; i < segments.size(); ++i) {
        if (i > 0) out.push_back('/');
        out.append(segments[i]);
    }
    if (hadTrailingSlash && !out.empty() && out.back() != '/') out.push_back('/');
    return out;
}

std::string ResolveRelativeAssetPath(const std::string& relativePath, const std::string& baseFilePath) {
    const std::string normRel  = NormalizeAssetPath(relativePath);
    const std::string normBase = NormalizeAssetPath(baseFilePath);
    if (normRel.empty()) return normBase;
    if (normRel[0] == '/' || (normRel.size() >= 2 && normRel[1] == ':')) return normRel;

    const size_t slashPos = normBase.find_last_of('/');
    return (slashPos == std::string::npos) ? normRel : NormalizeAssetPath(normBase.substr(0, slashPos + 1) + normRel);
}

std::string ReplaceFileExtension(const std::string& path, const std::string& newExt) {
    const std::string norm     = NormalizeAssetPath(path);
    const size_t      slashPos = norm.find_last_of('/');
    const size_t      dotPos   = norm.find_last_of('.');
    if (dotPos == std::string::npos || (slashPos != std::string::npos && dotPos < slashPos)) return norm + newExt;
    return norm.substr(0, dotPos) + newExt;
}

namespace {

std::string StripLeadingDotDotSegments(std::string_view normalizedPath) {
    size_t pos = 0;
    while (pos + 3 <= normalizedPath.size() && normalizedPath.compare(pos, 3, "../") == 0) {
        pos += 3;
    }
    return (normalizedPath.compare(pos, std::string_view::npos, "..") == 0)
               ? std::string()
               : std::string(normalizedPath.substr(pos));
}

std::string StripBakedPublishSegment(std::string_view normalizedPath) {
    if (normalizedPath.empty()) return {};
    constexpr std::string_view kPublish = "publish";
    auto eqAsciiCI = [](std::string_view a, std::string_view b) noexcept {
        if (a.size() != b.size()) return false;
        for (size_t i = 0; i < a.size(); ++i) {
            const unsigned char ca = static_cast<unsigned char>(a[i]);
            const unsigned char cb = static_cast<unsigned char>(b[i]);
            const unsigned char la = (ca >= 'A' && ca <= 'Z') ? static_cast<unsigned char>(ca + ('a' - 'A')) : ca;
            const unsigned char lb = (cb >= 'A' && cb <= 'Z') ? static_cast<unsigned char>(cb + ('a' - 'A')) : cb;
            if (la != lb) return false;
        }
        return true;
    };

    size_t pos = 0;
    while (pos < normalizedPath.size()) {
        const size_t           slash  = normalizedPath.find('/', pos);
        const size_t           segEnd = (slash == std::string_view::npos) ? normalizedPath.size() : slash;
        const std::string_view seg    = normalizedPath.substr(pos, segEnd - pos);
        if (eqAsciiCI(seg, kPublish) && slash != std::string_view::npos && slash + 1 < normalizedPath.size()) {
            std::string out;
            out.reserve(normalizedPath.size() - kPublish.size() - 1u);
            out.append(normalizedPath.substr(0, pos));
            out.append(normalizedPath.substr(slash + 1));
            return out;
        }
        if (slash == std::string_view::npos) break;
        pos = slash + 1;
    }
    return {};
}

std::string JoinNormalizedBaseAndRel(const std::string& normBase, const std::string& normRel) {
    if (normRel.empty()) return {};
    if (normRel[0] == '/' || (normRel.size() >= 2 && normRel[1] == ':')) return normRel;
    if (normBase.empty() || normBase == ".") return normRel;
    return NormalizeAssetPath(normBase.back() == '/' ? (normBase + normRel) : (normBase + "/" + normRel));
}

size_t MatchTextureExtensionLen(std::string_view filename) noexcept {
    static constexpr std::pair<std::string_view, size_t> kTexExts[] = {
        {".pvr.ccz", 8}, {".pvr.gz", 7}, {".jpeg", 5}, {".webp", 5},
        {".png", 4},     {".jpg", 4},    {".dds", 4},  {".pvr", 4},
        {".pkm", 4},
    };
    for (const auto& [ext, len] : kTexExts) {
        if (endsWithAsciiCI(filename, ext)) return len;
    }
    return 0;
}

bool IsCocosEditorPlaceholderPath(std::string_view normPath, std::string_view baseName) noexcept {
    if (normPath == "GUI/image.png" || normPath == "GUI/button.png" ||
        normPath.ends_with("/GUI/image.png") || normPath.ends_with("/GUI/button.png") ||
        normPath.find("EditorDefaultRes") != std::string_view::npos ||
        normPath.starts_with("Default/") || normPath.find("/Default/") != std::string_view::npos) {
        return true;
    }
    return std::any_of(baseName.begin(), baseName.end(), [](char ch) noexcept {
        return static_cast<unsigned char>(ch) >= 0x80u;
    });
}

} // namespace

std::vector<std::string> BuildPbLocalAssetCandidatePaths(const std::string& rawRelPath,
                                                         const std::string& baseDir) {
    std::vector<std::string> out;
    const std::string        normRel = NormalizeAssetPath(rawRelPath);
    if (normRel.empty()) return out;

    const std::string normBase = NormalizeAssetPath(baseDir);
    const std::string joined   = JoinNormalizedBaseAndRel(normBase, normRel);
    gclient::common::appendUniqueString(out, joined);

    if (const std::string noPubJoined = StripBakedPublishSegment(joined); !noPubJoined.empty()) {
        gclient::common::appendUniqueString(out, noPubJoined);
    }
    const std::string noPubRel = StripBakedPublishSegment(normRel);
    if (!noPubRel.empty()) {
        gclient::common::appendUniqueString(out, JoinNormalizedBaseAndRel(normBase, noPubRel));
    }

    gclient::common::appendUniqueString(out, normRel);
    if (!noPubRel.empty()) {
        gclient::common::appendUniqueString(out, noPubRel);
    }

    const std::string strippedDotDot = StripLeadingDotDotSegments(normRel);
    gclient::common::appendUniqueString(out, strippedDotDot);
    if (const std::string noPubStripped = StripBakedPublishSegment(strippedDotDot); !noPubStripped.empty()) {
        gclient::common::appendUniqueString(out, JoinNormalizedBaseAndRel(normBase, noPubStripped));
        gclient::common::appendUniqueString(out, noPubStripped);
    }

    return out;
}

std::vector<std::string> BuildPbFallbackTextureCandidatePaths(const std::string& rawRelPath) {
    std::vector<std::string> out;
    const std::string        norm = NormalizeAssetPath(rawRelPath);
    if (norm.empty()) return out;

    const size_t           slash = norm.find_last_of('/');
    const std::string_view base  = (slash == std::string::npos) ? std::string_view(norm)
                                                                : std::string_view(norm).substr(slash + 1);
    if (base.empty() || IsCocosEditorPlaceholderPath(norm, base)) return out;

    const size_t extLen = MatchTextureExtensionLen(base);
    if (extLen == 0 || base.size() <= extLen) return out;

    const std::string_view stem = base.substr(0, base.size() - extLen);
    if (stem.size() < 5u) return out;
    const bool hasAsciiLetter = std::any_of(stem.begin(), stem.end(), [](char ch) noexcept {
        return (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z');
    });
    if (!hasAsciiLetter) return out;

    static constexpr std::string_view kFallbackTextureRoots[] = {
        "gameImage/priceIcon/",
        "gameImage/frame/",
        "gameImage/icon/ploy/",
        "gameImage/icon/item/",
        "gameImage/icon/skill/",
        "gameImage/icon/bingfu/",
        "gameImage/icon/fashion/",
        "gameImage/icon/hero/",
        "gameImage/clanImage/",
        "gameImage/halidom/",
        "gameImage/TrialRoad/",
        "gameImage/collection/",
        "gameImage/cake/",
        "jsonUI/publicSource/icon/",
        "jsonUI/publicSource/bg/",
        "jsonUI/publicSource/button/",
        "jsonUI/publicSource/word/",
        "jsonUI/publicSource/title/",
        "jsonUI/publicSource/bar/",
        "jsonUI/publicSource/big/",
        "jsonUI/uiSource/activity/",
        "jsonUI/uiSource/hero_traygold/",
    };

    out.reserve(std::size(kFallbackTextureRoots));
    for (const std::string_view root : kFallbackTextureRoots) {
        std::string cand;
        cand.reserve(root.size() + base.size());
        cand.append(root);
        cand.append(base);
        if (cand != norm) {
            gclient::common::appendUniqueString(out, std::move(cand));
        }
    }
    return out;
}

#if defined(_WIN32) && (defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD))
namespace {
FILE* OpenWin32ReadBinary(const std::string& utf8OrLocalPath) {
    auto openNormalizedWide = [](std::wstring wide) -> FILE* {
        if (wide.empty()) return nullptr;
        std::replace(wide.begin(), wide.end(), L'/', L'\\');
        return ::_wfopen(wide.c_str(), L"rb");
    };

    const std::wstring utf8Wide = gclient::utf8::utf8ToWide(utf8OrLocalPath);
    if (FILE* fp = openNormalizedWide(utf8Wide)) return fp;

    const bool hasNonAscii = std::any_of(utf8OrLocalPath.begin(), utf8OrLocalPath.end(),
                                         [](char ch) { return static_cast<unsigned char>(ch) >= 0x80u; });
    if (!hasNonAscii) return nullptr;

    const int req = ::MultiByteToWideChar(CP_ACP, 0, utf8OrLocalPath.data(),
                                          static_cast<int>(utf8OrLocalPath.size()), nullptr, 0);
    if (req <= 0) return nullptr;
    std::wstring acpWide(static_cast<size_t>(req), L'\0');
    if (::MultiByteToWideChar(CP_ACP, 0, utf8OrLocalPath.data(), static_cast<int>(utf8OrLocalPath.size()),
                              acpWide.data(), req) <= 0 || acpWide == utf8Wide) {
        return nullptr;
    }
    return openNormalizedWide(std::move(acpWide));
}

unsigned char* ReadRawBinaryWin32(const std::string& utf8OrLocalPath, unsigned long* outSize) {
    if (outSize) *outSize = 0;
    if (utf8OrLocalPath.empty()) return nullptr;

    FILE* fp = OpenWin32ReadBinary(utf8OrLocalPath);
    if (!fp) return nullptr;
    if (::_fseeki64(fp, 0, SEEK_END) != 0) { std::fclose(fp); return nullptr; }
    const long long fileLen = ::_ftelli64(fp);
    if (fileLen <= 0 || fileLen > 0x7FFFFFFFLL || ::_fseeki64(fp, 0, SEEK_SET) != 0) {
        std::fclose(fp);
        return nullptr;
    }

    const size_t   rawLen = static_cast<size_t>(fileLen);
    unsigned char* buf    = new unsigned char[rawLen + kBtDecryptHeaderSize + 1u];
    const size_t   nRead  = std::fread(buf, 1u, rawLen, fp);
    std::fclose(fp);
    if (nRead != rawLen) { delete[] buf; return nullptr; }
    buf[rawLen] = '\0';
    if (outSize) *outSize = static_cast<unsigned long>(rawLen);
    return buf;
}
} // namespace
#endif

unsigned char* LoadAndDecryptFileData(const std::string& filePath,
                                      unsigned long* outSize,
                                      DecryptResult* outDiag) {
    if (outSize) *outSize = 0;
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    const std::string normPath = NormalizeAssetPath(filePath);
    if (normPath.empty()) return nullptr;

    PumpStartupKeepalive();

    unsigned long  rawSize  = 0;
    unsigned char* buffer   = nullptr;
    std::string    fullPath = normPath;

#if defined(_WIN32)
    if (normPath[0] == '/' || (normPath.size() >= 2 && normPath[1] == ':')) {
        buffer = ReadRawBinaryWin32(normPath, &rawSize);
    }
#endif

    if (!buffer) {
        auto* fu = ax::FileUtils::getInstance();
        if (!fu) return nullptr;

        const std::string compatNorm = gclient::compat::ResolveConvertedAssetPath(normPath);
        const bool        isAbs      = fu->isAbsolutePath(compatNorm);
        const std::string resolved   = isAbs ? compatNorm : fu->fullPathForFilename(compatNorm);
        if (!isAbs && resolved.empty()) return nullptr;
        fullPath = resolved.empty() ? compatNorm : resolved;
#if defined(_WIN32)
        buffer = ReadRawBinaryWin32(fullPath, &rawSize);
        if (!buffer && fullPath != compatNorm && isAbs) buffer = ReadRawBinaryWin32(compatNorm, &rawSize);
#endif
        if (!buffer) {
            const bool prevPopup = fu->isPopupNotify();
            fu->setPopupNotify(false);
            ax::Data fileData = fu->getDataFromFile(fullPath);
            fu->setPopupNotify(prevPopup);
            if (!fileData.isNull() && fileData.getSize() > 0) {
                rawSize = static_cast<unsigned long>(fileData.getSize());
                buffer  = new unsigned char[fileData.getSize() + kBtDecryptHeaderSize + 1u];
                std::memcpy(buffer, fileData.getBytes(), fileData.getSize());
                buffer[fileData.getSize()] = '\0';
            }
        }
    }

    if (!buffer || rawSize == 0) { delete[] buffer; return nullptr; }

    if (rawSize >= 4 && rawSize < kBtDecryptHeaderSize && readLE<uint32_t>(buffer) == kBtDecryptMagic) {
        DecryptResult diag;
        diag.status  = DecryptStatus::TruncatedHeader;
        diag.magic   = kBtDecryptMagic;
        diag.message = "Truncated 0xFEFEFEFE header (< 32 bytes)";
        LogDecryptFailure(diag, fullPath.c_str());
        if (outDiag) *outDiag = diag;
        delete[] buffer;
        return nullptr;
    }

    if (IsBtEncryptedBuffer(buffer, static_cast<size_t>(rawSize))) {
        size_t sz = static_cast<size_t>(rawSize);
        if (!DecryptBuffer(buffer, &sz, fullPath.c_str(), outDiag) || sz == 0) {
            delete[] buffer;
            return nullptr;
        }
        rawSize = static_cast<unsigned long>(sz);
    } else if (outDiag) {
        outDiag->status            = DecryptStatus::NotEncrypted;
        outDiag->actualPayloadSize = static_cast<size_t>(rawSize);
        outDiag->message           = "Plaintext or already decrypted by CCFileUtils";
    }

    if (rawSize >= 148u && std::memcmp(buffer, "DDS ", 4) == 0) {
        std::vector<uint8_t> ddsVec(buffer, buffer + rawSize);
        TranscodeBc7DdsToPvr3IfNeeded(ddsVec);
        if (ddsVec.size() != static_cast<size_t>(rawSize) || std::memcmp(ddsVec.data(), "PVR\x03", 4) == 0) {
            delete[] buffer;
            buffer  = new unsigned char[ddsVec.size() + 1u];
            rawSize = static_cast<unsigned long>(ddsVec.size());
            std::memcpy(buffer, ddsVec.data(), ddsVec.size());
        }
    }

    buffer[rawSize] = '\0';
    if (outSize) *outSize = rawSize;
    return buffer;
#else
    (void)filePath; (void)outDiag;
    return nullptr;
#endif
}

} // namespace gclient::assets

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#if defined(_WIN32)
#include "platform/win32/FileUtils-win32.h"
#elif defined(__linux__) && __has_include("platform/linux/FileUtils-linux.h")
#include "platform/linux/FileUtils-linux.h"
#endif

namespace gclient::assets {

#if defined(_WIN32)
using BtPlatformFileUtilsBase = ax::FileUtilsWin32;
#elif defined(__linux__) && __has_include("platform/linux/FileUtils-linux.h")
using BtPlatformFileUtilsBase = ax::FileUtilsLinux;
#else
using BtPlatformFileUtilsBase = ax::FileUtils;
#endif

namespace {

struct TransparentStringHash {
    using is_transparent = void;
    size_t operator()(std::string_view sv) const noexcept { return std::hash<std::string_view>{}(sv); }
    size_t operator()(const std::string& s) const noexcept { return std::hash<std::string_view>{}(s); }
};

using TransparentStringSet = std::unordered_set<std::string, TransparentStringHash, std::equal_to<>>;

struct SearchPathSnapshot {
    std::vector<std::string> paths;
    std::string              defaultResRoot;
    std::vector<uint8_t>     usable;
};

class BtDecryptFileUtils final : public BtPlatformFileUtilsBase {
public:
    static constexpr size_t kMaxNegativeRelCacheEntries = 32768;

    BtDecryptFileUtils() = default;

    using BtPlatformFileUtilsBase::writeStringToFile;
    using BtPlatformFileUtilsBase::writeDataToFile;
    using BtPlatformFileUtilsBase::writeValueMapToFile;
    using BtPlatformFileUtilsBase::writeValueVectorToFile;
    using BtPlatformFileUtilsBase::removeFile;
    using BtPlatformFileUtilsBase::removeDirectory;
    using BtPlatformFileUtilsBase::renameFile;
    using BtPlatformFileUtilsBase::createDirectories;

    bool initAndAdoptFrom(const ax::FileUtils* prev) {
        if (!BtPlatformFileUtilsBase::init()) return false;
        if (prev) {
            if (const auto prevPaths = prev->getOriginalSearchPaths(); !prevPaths.empty()) setSearchPaths(prevPaths);
            if (const auto prevWrite = prev->getWritablePath(); !prevWrite.empty()) setWritablePath(prevWrite);
        }
        return true;
    }

    void purgeCachedEntries() override {
        std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
        BtPlatformFileUtilsBase::purgeCachedEntries();
        invalidateLookupCachesLocked(false);
    }

    void setSearchPaths(const std::vector<std::string>& searchPaths) override {
        std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
        BtPlatformFileUtilsBase::setSearchPaths(searchPaths);
        invalidateLookupCachesLocked(false);
    }

    void setWritablePath(std::string_view writablePath) override {
        std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
        BtPlatformFileUtilsBase::setWritablePath(writablePath);
        invalidateLookupCachesLocked(false);
    }

    bool createDirectories(std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::createDirectories(p)); }
    bool writeToFile(const ax::ValueMap& d, std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::writeToFile(d, p)); }
    bool writeStringToFile(std::string_view s, std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::writeStringToFile(s, p)); }
    bool writeDataToFile(const ax::Data& d, std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::writeDataToFile(d, p)); }
    bool writeValueMapToFile(const ax::ValueMap& d, std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::writeValueMapToFile(d, p)); }
    bool writeValueVectorToFile(const ax::ValueVector& v, std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::writeValueVectorToFile(v, p)); }
    bool removeFile(std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::removeFile(p)); }
    bool removeDirectory(std::string_view p) const override { return mutate(BtPlatformFileUtilsBase::removeDirectory(p)); }
    bool renameFile(std::string_view p, std::string_view o, std::string_view n) const override { return mutate(BtPlatformFileUtilsBase::renameFile(p, o, n)); }
    bool renameFile(std::string_view o, std::string_view n) const override { return mutate(BtPlatformFileUtilsBase::renameFile(o, n)); }

    bool isFileExistInternal(std::string_view strFilePath) const override {
        if (IsPakVirtualPath(strFilePath)) return FindInMountedPaks(strFilePath);
#if defined(_WIN32)
        return BtPlatformFileUtilsBase::isFileExistInternal(strFilePath);
#else
        if (strFilePath.empty()) return false;
        const std::string full = (strFilePath[0] == '/') ? std::string(strFilePath)
                                                         : (_defaultResRootPath + std::string(strFilePath));
        struct stat sts {};
        return (::stat(full.c_str(), &sts) == 0 && S_ISREG(sts.st_mode));
#endif
    }

    std::string fullPathForFilename(std::string_view filename) const override {
        if (filename.empty()) return {};
        if (IsPakVirtualPath(filename)) {
            std::string canonicalPakPath;
            return (FindInMountedPaks(filename, nullptr, &canonicalPakPath) && !canonicalPakPath.empty())
                       ? (std::string(gclient::pak::kPakUriPrefix) + canonicalPakPath)
                       : std::string(filename);
        }

        auto extractConvertibleTexStem = [](std::string_view p, std::string_view& outStem) noexcept -> bool {
            if (endsWithAsciiCI(p, ".pvr.ccz")) { outStem = p.substr(0, p.size() - 8); return true; }
            if (endsWithAsciiCI(p, ".pkm") || endsWithAsciiCI(p, ".pvr") || endsWithAsciiCI(p, ".png")) {
                outStem = p.substr(0, p.size() - 4);
                return true;
            }
            return false;
        };

        if (isAbsolutePath(filename)) {
            if (this->isFileExistInternal(filename)) return std::string(filename);
            std::string_view absStem;
            if (extractConvertibleTexStem(filename, absStem)) {
                for (const char* ext : {".png", ".dds", ".webp"}) {
                    if (endsWithAsciiCI(filename, ext)) continue;
                    std::string alt(absStem);
                    alt.append(ext);
                    if (this->isFileExistInternal(alt)) return alt;
                }
            }
            return std::string(filename);
        }

        std::shared_ptr<const SearchPathSnapshot> snap;
        {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            ensureSearchPathsSyncedLocked();
            if (auto hitIt = _fullPathCache.find(filename); hitIt != _fullPathCache.end()) return hitIt->second;
            if (m_missingRelPathCache.find(filename) != m_missingRelPathCache.end()) return {};
            snap = m_searchSnapshot;
        }

        const bool hasDotDot = (filename.find("..") != std::string_view::npos);
        const bool isLua     = endsWithAsciiCI(filename, ".lua");
        const bool isDb      = endsWithAsciiCI(filename, ".db");
        auto dirEndsWith = [](std::string_view p, std::string_view seg) noexcept {
            p = stripTrailingSlashes(p);
            if (p.size() <= seg.size()) return false;
            const char sep = p[p.size() - seg.size() - 1];
            return (sep == '/' || sep == '\\') && endsWithAsciiCI(p, seg);
        };
        auto cacheAndReturn = [&](std::string resolved) -> std::string {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            if (m_searchSnapshot == snap) _fullPathCache.emplace(filename, resolved);
            return resolved;
        };
        auto probeSnap = [&](std::string_view query, bool allowScriptAndDb) -> std::string {
            for (size_t i = 0; i < snap->paths.size(); ++i) {
                if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) continue;
                const std::string& sp = snap->paths[i];
                if (!hasDotDot) {
                    if ((!allowScriptAndDb || !isLua) && dirEndsWith(sp, "scripts")) continue;
                    if ((!allowScriptAndDb || !isDb) && dirEndsWith(sp, "database")) continue;
                }
                if (std::string res = this->getPathForFilename(query, sp); !res.empty()) return res;
            }
            return {};
        };

        if (snap) {
            if (std::string res = probeSnap(filename, /*allowScriptAndDb=*/true); !res.empty()) {
                return cacheAndReturn(std::move(res));
            }
            std::string_view relStem;
            if (extractConvertibleTexStem(filename, relStem)) {
                for (const char* ext : {".png", ".dds", ".webp"}) {
                    if (endsWithAsciiCI(filename, ext)) continue;
                    std::string altRel(relStem);
                    altRel.append(ext);
                    if (std::string res = probeSnap(altRel, /*allowScriptAndDb=*/false); !res.empty()) {
                        return cacheAndReturn(std::move(res));
                    }
                }
            }
            if (startsWithAsciiCI(filename, "publicSource/") || startsWithAsciiCI(filename, "uiSource/") ||
                startsWithAsciiCI(filename, "uiSourcePkg/")) {
                if (std::string res = probeSnap("jsonUI/" + std::string(filename), /*allowScriptAndDb=*/false); !res.empty()) {
                    return cacheAndReturn(std::move(res));
                }
            }
        }

        std::string canonicalPakPath;
        if (FindInMountedPaks(filename, nullptr, &canonicalPakPath)) {
            std::string vpath(gclient::pak::kPakUriPrefix);
            vpath.append(!canonicalPakPath.empty() ? canonicalPakPath : gclient::pak::normalizePakKey(filename));
            return cacheAndReturn(std::move(vpath));
        }

        {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            if (m_searchSnapshot == snap) {
                if (m_missingRelPathCache.size() >= kMaxNegativeRelCacheEntries) m_missingRelPathCache.clear();
                m_missingRelPathCache.emplace(filename);
            }
        }
        if (isPopupNotify()) {
            AXLOGD("fullPathForFilename: No file found at {}. Possible missing file.", filename);
        }
        return {};
    }

    ax::FileUtils::Status getContents(std::string_view filename, ax::ResizableBuffer* buffer) const override {
        PumpStartupKeepalive();
        auto tryDecryptInPlace = [&]() {
            if (buffer && buffer->buffer() != nullptr && buffer->size() >= 16u) {
                auto*  raw = static_cast<uint8_t*>(buffer->buffer());
                size_t sz  = buffer->size();
                if (IsBtEncryptedBuffer(raw, sz)) {
                    const std::string fname(filename);
                    if (DecryptBuffer(raw, &sz, fname.c_str(), nullptr)) buffer->resize(sz);
                }
            }
        };
        auto tryLoadFromPak = [&]() -> bool {
            std::vector<uint8_t> bytes;
            if (!FindInMountedPaks(filename, &bytes) || !buffer) return false;
            buffer->resize(bytes.size());
            if (!bytes.empty() && buffer->buffer() != nullptr) {
                std::memcpy(buffer->buffer(), bytes.data(), bytes.size());
            }
            tryDecryptInPlace();
            return true;
        };

        if (IsPakVirtualPath(filename)) {
            return tryLoadFromPak() ? ax::FileUtils::Status::OK : ax::FileUtils::Status::NotExists;
        }

        const auto st = BtPlatformFileUtilsBase::getContents(filename, buffer);
        if (st == ax::FileUtils::Status::OK) {
            tryDecryptInPlace();
            if (buffer && buffer->buffer() != nullptr && buffer->size() >= 148u) {
                const auto* raw = static_cast<const uint8_t*>(buffer->buffer());
                if (std::memcmp(raw, "DDS ", 4) == 0) {
                    std::vector<uint8_t> ddsBytes(raw, raw + buffer->size());
                    TranscodeBc7DdsToPvr3IfNeeded(ddsBytes);
                    buffer->resize(ddsBytes.size());
                    if (!ddsBytes.empty() && buffer->buffer() != nullptr) {
                        std::memcpy(buffer->buffer(), ddsBytes.data(), ddsBytes.size());
                    }
                }
            }
            return st;
        }
        return tryLoadFromPak() ? ax::FileUtils::Status::OK : st;
    }

private:
    bool mutate(bool ok) const {
        if (ok) {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            invalidateLookupCachesLocked(true);
        }
        return ok;
    }

    void invalidateLookupCachesLocked(bool clearBaseCaches) const {
        if (clearBaseCaches) {
            _fullPathCache.clear();
            _fullPathCacheDir.clear();
        }
        m_missingRelPathCache.clear();
        m_searchSnapshot.reset();
        BumpAssetLookupEpoch();
    }

    void ensureSearchPathsSyncedLocked() const {
        if (m_searchSnapshot && m_searchSnapshot->paths == _searchPathArray &&
            m_searchSnapshot->defaultResRoot == _defaultResRootPath) {
            return;
        }
        if (m_searchSnapshot) {
            _fullPathCache.clear();
            _fullPathCacheDir.clear();
            m_missingRelPathCache.clear();
            BumpAssetLookupEpoch();
        }

        auto nextSnap            = std::make_shared<SearchPathSnapshot>();
        nextSnap->paths          = _searchPathArray;
        nextSnap->defaultResRoot = _defaultResRootPath;
        nextSnap->usable.assign(nextSnap->paths.size(), 1u);

        for (size_t i = 0; i < nextSnap->paths.size(); ++i) {
            const std::string_view sp = stripTrailingSlashes(nextSnap->paths[i], /*keepRootSlash=*/true);
            if (sp.empty()) continue;
            std::error_code ec;
            const std::filesystem::path spFs = gclient::utf8::utf8ToFsPath(sp);
            const std::filesystem::file_status st = std::filesystem::status(spFs, ec);
            if (st.type() == std::filesystem::file_type::not_found) { nextSnap->usable[i] = 0u; continue; }
            if (ec) continue;
            if (st.type() != std::filesystem::file_type::directory) { nextSnap->usable[i] = 0u; continue; }
            ec.clear();
            const bool emptyDir = std::filesystem::is_empty(spFs, ec);
            nextSnap->usable[i] = (!ec && emptyDir) ? 0u : 1u;
        }
        m_searchSnapshot = std::move(nextSnap);
    }

    mutable std::mutex                                m_lookupCacheMutex;
    mutable std::shared_ptr<const SearchPathSnapshot> m_searchSnapshot;
    mutable TransparentStringSet                      m_missingRelPathCache;
};

} // namespace
} // namespace gclient::assets
#endif

namespace gclient::assets {

bool MountAssetPak(const std::string& pakPath) {
    auto pak = std::make_shared<gclient::pak::KestrelAssetPak>();
    if (!pak->open(pakPath)) return false;
    const uint32_t entries = pak->entryCount();
    {
        std::lock_guard<std::mutex> lock(g_mountedAssetPaksMutex);
        g_mountedAssetPaks.push_back(std::move(pak));
    }
    BumpAssetLookupEpoch();
    const std::string msg = "Mounted KPAK100 asset pack '" + pakPath + "' (" + std::to_string(entries) + " entries)";
    LogMessage("INFO", msg.c_str());
    return true;
}

void UnmountAllAssetPaks() {
    {
        std::lock_guard<std::mutex> lock(g_mountedAssetPaksMutex);
        g_mountedAssetPaks.clear();
    }
    BumpAssetLookupEpoch();
}

void SetRenderThreadId() noexcept {
    g_renderThreadId = std::this_thread::get_id();
    g_renderThreadIdSet.store(true, std::memory_order_release);
}

void SetBc7GpuPassthroughEnabled(bool enabled) noexcept {
    g_bc7GpuPassthrough.store(enabled, std::memory_order_release);
}

bool IsBc7GpuPassthroughEnabled() noexcept {
    return g_bc7GpuPassthrough.load(std::memory_order_acquire);
}

uint64_t GetBcdecMainThreadCount() noexcept {
    return g_bcdecMainThreadCount.load(std::memory_order_relaxed);
}

uint64_t GetBcdecWorkerThreadCount() noexcept {
    return g_bcdecWorkerThreadCount.load(std::memory_order_relaxed);
}

void ResetBcdecCounters() noexcept {
    g_bcdecMainThreadCount.store(0u, std::memory_order_relaxed);
    g_bcdecWorkerThreadCount.store(0u, std::memory_order_relaxed);
}

void InstallBtDecryptHook(cocos2d::CCFileUtils* fileUtils) {
    WarnIfKeysMissingOnce();
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    cocos2d::CCFileUtils* fu = fileUtils ? fileUtils : ax::FileUtils::getInstance();
    if (!fu) {
        LogMessage("ERROR", "InstallBtDecryptHook called before CCFileUtils::sharedFileUtils() is ready");
        return;
    }
    if (dynamic_cast<BtDecryptFileUtils*>(fu) != nullptr) return;
    auto* delegate = new BtDecryptFileUtils();
    if (delegate->initAndAdoptFrom(fu)) {
        ax::FileUtils::setDelegate(delegate);
        BumpAssetLookupEpoch();
    } else {
        delete delegate;
    }
#else
    (void)fileUtils;
#endif
}

} // namespace gclient::assets

bool bt_decrypt(unsigned char* data, unsigned long* size) {
    if (!data || !size) return false;
    size_t     sz = static_cast<size_t>(*size);
    const bool ok = gclient::assets::DecryptBuffer(data, &sz, nullptr, nullptr);
    if (ok) *size = static_cast<unsigned long>(sz);
    return ok;
}

bool bt_decrypt_u64(uint8_t* data, uint64_t* size) {
    if (!data || !size || *size > 0xFFFFFFFFull) return false;
    size_t     sz = static_cast<size_t>(*size);
    const bool ok = gclient::assets::DecryptBuffer(data, &sz, nullptr, nullptr);
    if (ok) *size = static_cast<uint64_t>(sz);
    return ok;
}

uint32_t decrypt_basic(uint8_t* data, int totalSize) {
    return (totalSize < 0) ? 3u : gclient::assets::DecryptBasic(data, static_cast<uint32_t>(totalSize), nullptr);
}
