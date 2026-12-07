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
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <unordered_map>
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

namespace gclient {
namespace assets {

namespace {

using gclient::common::readLE;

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

// Axmol 2.11.5 Image::initWithS3TCData only supports DXT1/DXT3/DXT5 and has no
// DX10/BC7 pixel format, so BC7 DX10 .dds blobs from KPAK200 would otherwise
// fail with "unsupported pixelformat: ffff" and render as solid black quads.
// Decode BC7 blocks on-the-fly into an uncompressed PVRv3 RGBA8888 buffer
// (52-byte header + raw RGBA8 pixels, zero re-encoding overhead).
void TranscodeBc7DdsToPvr3IfNeeded(std::vector<uint8_t>& bytes) {
    // 4B magic ("DDS ") + 124B DDS_HEADER + 20B DDS_HEADER_DXT10 = 148 bytes
    if (bytes.size() < 148) return;
    if (bytes[0] != 'D' || bytes[1] != 'D' || bytes[2] != 'S' || bytes[3] != ' ') return;

    auto readU32 = [&](size_t off) -> uint32_t {
        uint32_t v = 0;
        std::memcpy(&v, bytes.data() + off, sizeof(v));
        return v;
    };

    const uint32_t height     = readU32(12);
    const uint32_t width      = readU32(16);
    const uint32_t fourCC     = readU32(84);
    const uint32_t dxgiFormat = readU32(128);
    // "DX10" = 0x30315844; DXGI_FORMAT_BC7_UNORM = 98, DXGI_FORMAT_BC7_UNORM_SRGB = 99
    if (fourCC != 0x30315844u || (dxgiFormat != 98u && dxgiFormat != 99u)) return;
    if (width == 0 || height == 0 || width > 16384u || height > 16384u) return;

    const uint32_t blocksX = (width + 3u) / 4u;
    const uint32_t blocksY = (height + 3u) / 4u;
    const size_t expectedBlocksBytes = static_cast<size_t>(blocksX) * blocksY * BCDEC_BC7_BLOCK_SIZE;
    if (bytes.size() < 148u + expectedBlocksBytes) return;

#pragma pack(push, 1)
    struct Pvr3Hdr {
        uint32_t version;
        uint32_t flags;
        uint64_t pixelFormat;
        uint32_t colorSpace;
        uint32_t channelType;
        uint32_t height;
        uint32_t width;
        uint32_t depth;
        uint32_t numberOfSurfaces;
        uint32_t numberOfFaces;
        uint32_t numberOfMipmaps;
        uint32_t metadataLength;
    };
#pragma pack(pop)
    static_assert(sizeof(Pvr3Hdr) == 52, "Pvr3Hdr must be 52 bytes");

    const size_t pixelBytes = static_cast<size_t>(width) * height * 4u;
    std::vector<uint8_t> out(sizeof(Pvr3Hdr) + pixelBytes);

    Pvr3Hdr hdr{};
    hdr.version          = 0x03525650u; // "PVR\x03"
    hdr.flags            = 0x02u;       // PVR3TextureFlag::PremultipliedAlpha (Axmol does NOT premultiply PVRv3 on load)
    hdr.pixelFormat      = 0x0808080861626772ULL; // PVR3TexturePixelFormat::RGBA8888
    hdr.colorSpace       = 0u;
    hdr.channelType      = 0u;
    hdr.height           = height;
    hdr.width            = width;
    hdr.depth            = 1u;
    hdr.numberOfSurfaces = 1u;
    hdr.numberOfFaces    = 1u;
    hdr.numberOfMipmaps  = 1u;
    hdr.metadataLength   = 0u;
    std::memcpy(out.data(), &hdr, sizeof(hdr));

    const uint8_t* srcBlocks = bytes.data() + 148u;
    uint8_t* dstPixels       = out.data() + sizeof(Pvr3Hdr);
    const int dstPitch       = static_cast<int>(width * 4u);

    for (uint32_t by = 0; by < blocksY; ++by) {
        for (uint32_t bx = 0; bx < blocksX; ++bx) {
            const uint8_t* blk = srcBlocks + (static_cast<size_t>(by) * blocksX + bx) * BCDEC_BC7_BLOCK_SIZE;
            if ((bx + 1u) * 4u <= width && (by + 1u) * 4u <= height) {
                uint8_t* dst = dstPixels + (static_cast<size_t>(by * 4u) * width + bx * 4u) * 4u;
                bcdec_bc7(blk, dst, dstPitch);
            } else {
                uint8_t tmp[4 * 4 * 4];
                bcdec_bc7(blk, tmp, 16);
                const uint32_t maxY = (height - by * 4u < 4u) ? (height - by * 4u) : 4u;
                const uint32_t maxX = (width - bx * 4u < 4u) ? (width - bx * 4u) : 4u;
                for (uint32_t py = 0; py < maxY; ++py) {
                    std::memcpy(
                        dstPixels + (static_cast<size_t>(by * 4u + py) * width + bx * 4u) * 4u,
                        tmp + py * 16u,
                        maxX * 4u);
                }
            }
        }
    }

    // Premultiply RGB by Alpha in-place so BlendFunc::ALPHA_PREMULTIPLIED and SCREEN/ADDITIVE armatures render cleanly
    for (size_t i = 0; i < pixelBytes; i += 4u) {
        const uint32_t a = dstPixels[i + 3u];
        if (a == 0u) {
            dstPixels[i + 0u] = 0u;
            dstPixels[i + 1u] = 0u;
            dstPixels[i + 2u] = 0u;
        } else if (a < 255u) {
            dstPixels[i + 0u] = static_cast<uint8_t>((dstPixels[i + 0u] * a + 127u) / 255u);
            dstPixels[i + 1u] = static_cast<uint8_t>((dstPixels[i + 1u] * a + 127u) / 255u);
            dstPixels[i + 2u] = static_cast<uint8_t>((dstPixels[i + 2u] * a + 127u) / 255u);
        }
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
    return p.size() >= gclient::pak::kPakUriPrefix.size() &&
           gclient::pak::asciiEqualsIgnoreCase(
               p.substr(0, gclient::pak::kPakUriPrefix.size()),
               gclient::pak::kPakUriPrefix);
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
    gclient::diagnostics::CrashAndTelemetry::log(
        ParseLogLevel(safeLevel), "BtDecryptHook", "%s", safeText);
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
    if (g_warnedMissingKeys.load(std::memory_order_relaxed) || HasDecryptKeys()) {
        return;
    }
    bool expected = false;
    if (g_warnedMissingKeys.compare_exchange_strong(expected, true)) {
        LogMessage(
            "WARN",
            "07_bt_decrypt_keys.inc is not present and no runtime key tables are registered. "
            "Encrypted assets with 0xFEFEFEFE headers will fail decryption until key tables are supplied.");
    }
}

BtKeyEntry ResolveKeyTable(uint8_t keyIndex) {
    if (keyIndex > kBtMaxKeyIndex) return {};
    {
        std::lock_guard<std::mutex> lock(g_runtimeKeyTablesMutex);
        if (g_runtimeKeyTables[keyIndex].data != nullptr &&
            g_runtimeKeyTables[keyIndex].length > 0) {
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

uint64_t GetAssetLookupEpoch() noexcept {
    return g_assetLookupEpoch.load(std::memory_order_acquire);
}

void BumpAssetLookupEpoch() noexcept {
    g_assetLookupEpoch.fetch_add(1, std::memory_order_acq_rel);
}

void SetStartupKeepaliveCallback(StartupKeepaliveCallback callback) noexcept {
    g_startupKeepaliveCallback.store(callback, std::memory_order_release);
}

void PumpStartupKeepalive() noexcept {
    if (StartupKeepaliveCallback cb = g_startupKeepaliveCallback.load(std::memory_order_acquire)) {
        cb();
    }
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
    if (keyIndex > kBtMaxKeyIndex || keyData == nullptr || keyLength == 0 ||
        keyLength > kBtMaxKeyLength) {
        return false;
    }
    std::lock_guard<std::mutex> lock(g_runtimeKeyTablesMutex);
    g_runtimeKeyStorage[keyIndex].assign(keyData, keyData + keyLength);
    g_runtimeKeyTables[keyIndex].data   = g_runtimeKeyStorage[keyIndex].data();
    g_runtimeKeyTables[keyIndex].length = keyLength;
    return true;
}

bool IsBtEncryptedBuffer(const uint8_t* data, size_t size) {
    return data != nullptr && size >= kBtDecryptHeaderSize &&
           readLE<uint32_t>(data) == kBtDecryptMagic;
}

void LogDecryptFailure(const DecryptResult& diag, const char* contextPath) {
    char buf[512];
    std::snprintf(
        buf,
        sizeof(buf),
        "status=%s path=\"%s\" magic=0x%08X algo=%u keyIndex=%u headerPayload=%u actualPayload=%zu detail=\"%s\"",
        StatusToString(diag.status),
        contextPath ? contextPath : "<memory>",
        diag.magic,
        static_cast<unsigned>(diag.algoIndex),
        static_cast<unsigned>(diag.keyIndex),
        diag.headerPayloadSize,
        diag.actualPayloadSize,
        diag.message.c_str());
    LogMessage("ERROR", buf);
}

uint32_t DecryptBasic(uint8_t* data, uint32_t totalSize, DecryptResult* outDiag) {
    DecryptResult diag;
    auto finish = [&](DecryptStatus st, const char* msg, uint32_t rc) -> uint32_t {
        diag.status  = st;
        diag.message = msg;
        if (outDiag) *outDiag = diag;
        return rc;
    };

    if (data == nullptr) {
        return finish(DecryptStatus::InvalidBuffer, "Null buffer passed to DecryptBasic", 3u);
    }
    if (totalSize < kBtDecryptHeaderSize) {
        diag.actualPayloadSize = 0;
        return finish(DecryptStatus::TruncatedHeader,
                      "Buffer smaller than 32-byte Game Client header",
                      3u);
    }

    diag.magic             = readLE<uint32_t>(data);
    diag.headerPayloadSize = readLE<uint32_t>(data + 4);
    diag.algoIndex         = data[8];
    diag.keyIndex          = data[9];

    if (diag.magic != kBtDecryptMagic) {
        return finish(DecryptStatus::NotEncrypted, "Missing 0xFEFEFEFE magic in DecryptBasic", 3u);
    }
    if (diag.algoIndex != 0 && diag.algoIndex != 1) {
        return finish(DecryptStatus::UnsupportedAlgoIndex,
                      "Unsupported encryption algorithm index in DecryptBasic",
                      3u);
    }

    const uint32_t payloadLen = totalSize - static_cast<uint32_t>(kBtDecryptHeaderSize);
    diag.actualPayloadSize    = payloadLen;

    if (payloadLen != diag.headerPayloadSize) {
        return finish(DecryptStatus::PayloadLengthMismatch,
                      "Header payload size does not match (totalSize - 32)",
                      3u);
    }
    if (diag.keyIndex > kBtMaxKeyIndex) {
        return finish(DecryptStatus::InvalidKeyIndex, "Key index out of range (expected 0..15)", 3u);
    }

    const BtKeyEntry key = ResolveKeyTable(diag.keyIndex);
    if (key.data == nullptr || key.length == 0) {
        WarnIfKeysMissingOnce();
        return finish(DecryptStatus::MissingKeyTable,
                      "Key table slot is empty (drop 07_bt_decrypt_keys.inc or register key)",
                      3u);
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

bool DecryptBuffer(uint8_t* data,
                   size_t* size,
                   const char* contextPath,
                   DecryptResult* outDiag) {
    DecryptResult diag;
    auto fail = [&](DecryptStatus st, const char* msg, bool logErr) -> bool {
        diag.status  = st;
        diag.message = msg;
        if (logErr) LogDecryptFailure(diag, contextPath);
        if (outDiag) *outDiag = diag;
        return false;
    };

    if (data == nullptr || size == nullptr) {
        return fail(DecryptStatus::InvalidBuffer, "Null data or size pointer", true);
    }
    if (*size < kBtDecryptHeaderSize) {
        diag.actualPayloadSize = *size;
        return fail(DecryptStatus::NotEncrypted,
                    "Buffer shorter than 32-byte header; treating as plaintext",
                    false);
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
        return fail(DecryptStatus::UnsupportedAlgoIndex,
                    "Unsupported encryption algorithm index in header[8]",
                    true);
    }

    if (DecryptBasic(data, static_cast<uint32_t>(*size), &diag) != 0u) {
        LogDecryptFailure(diag, contextPath);
        if (outDiag) *outDiag = diag;
        return false;
    }

    const size_t payloadLen = *size - kBtDecryptHeaderSize;
    if (payloadLen > 0) {
        std::memmove(data, data + kBtDecryptHeaderSize, payloadLen);
    }
    data[payloadLen] = '\0';
    if constexpr (kBtDecryptHeaderSize > 1) {
        std::memset(data + payloadLen + 1, 0, kBtDecryptHeaderSize - 1);
    }
    *size = payloadLen;

    if (outDiag) *outDiag = diag;
    return true;
}

std::string NormalizeAssetPath(const std::string& rawPath) {
    if (rawPath.empty()) return {};

    std::string unified;
    unified.reserve(rawPath.size());
    for (char c : rawPath) {
        unified.push_back(c == '\\' ? '/' : c);
    }

    std::string prefix;
    size_t      pos                  = 0;
    bool        isAbsolute           = false;
    size_t      minProtectedSegments = 0;

    if (unified.size() >= 2 && unified[0] == '/' && unified[1] == '/' &&
        (unified.size() == 2 || unified[2] != '/')) {
        prefix               = "//";
        pos                  = 2;
        isAbsolute           = true;
        minProtectedSegments = 2;
    } else if (unified[0] == '/') {
        prefix     = "/";
        isAbsolute = true;
        while (pos < unified.size() && unified[pos] == '/') ++pos;
    } else if (unified.size() >= 2 &&
               std::isalpha(static_cast<unsigned char>(unified[0])) &&
               unified[1] == ':') {
        if (unified.size() >= 3 && unified[2] == '/') {
            prefix     = unified.substr(0, 3);
            pos        = 3;
            isAbsolute = true;
            while (pos < unified.size() && unified[pos] == '/') ++pos;
        } else {
            prefix     = unified.substr(0, 2);
            pos        = 2;
            isAbsolute = false;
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
            if (segments.size() > minProtectedSegments && segments.back() != "..") {
                segments.pop_back();
            } else if (!isAbsolute) {
                segments.push_back(std::move(seg));
            }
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
    if (hadTrailingSlash && !out.empty() && out.back() != '/') {
        out.push_back('/');
    }
    return out;
}

std::string ResolveRelativeAssetPath(const std::string& relativePath,
                                     const std::string& baseFilePath) {
    const std::string normRel  = NormalizeAssetPath(relativePath);
    const std::string normBase = NormalizeAssetPath(baseFilePath);
    if (normRel.empty()) return normBase;
    if (normRel[0] == '/' || (normRel.size() >= 2 && normRel[1] == ':')) return normRel;

    const size_t slashPos = normBase.find_last_of('/');
    if (slashPos == std::string::npos) return normRel;
    return NormalizeAssetPath(normBase.substr(0, slashPos + 1) + normRel);
}

std::string ReplaceFileExtension(const std::string& path, const std::string& newExt) {
    const std::string norm     = NormalizeAssetPath(path);
    const size_t      slashPos = norm.find_last_of('/');
    const size_t      dotPos   = norm.find_last_of('.');
    if (dotPos == std::string::npos || (slashPos != std::string::npos && dotPos < slashPos)) {
        return norm + newExt;
    }
    return norm.substr(0, dotPos) + newExt;
}

#if defined(_WIN32) && (defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD))
namespace {
FILE* OpenWin32ReadBinary(const std::string& utf8OrLocalPath) {
    auto openNormalizedWide = [](std::wstring wide) -> FILE* {
        if (wide.empty()) return nullptr;
        for (wchar_t& ch : wide) {
            if (ch == L'/') ch = L'\\';
        }
        return ::_wfopen(wide.c_str(), L"rb");
    };

    const std::wstring utf8Wide = gclient::utf8::utf8ToWide(utf8OrLocalPath);
    if (FILE* fp = openNormalizedWide(utf8Wide)) {
        return fp;
    }

    const bool hasNonAscii = std::any_of(
        utf8OrLocalPath.begin(), utf8OrLocalPath.end(),
        [](char ch) { return static_cast<unsigned char>(ch) >= 0x80u; });
    if (!hasNonAscii) return nullptr;

    const int req = ::MultiByteToWideChar(
        CP_ACP, 0, utf8OrLocalPath.data(), static_cast<int>(utf8OrLocalPath.size()), nullptr, 0);
    if (req <= 0) return nullptr;
    std::wstring acpWide(static_cast<size_t>(req), L'\0');
    if (::MultiByteToWideChar(CP_ACP, 0, utf8OrLocalPath.data(),
                              static_cast<int>(utf8OrLocalPath.size()), acpWide.data(), req) <= 0) {
        return nullptr;
    }
    if (acpWide == utf8Wide) return nullptr;
    return openNormalizedWide(std::move(acpWide));
}

unsigned char* ReadRawBinaryWin32(const std::string& utf8OrLocalPath, unsigned long* outSize) {
    if (outSize) *outSize = 0;
    if (utf8OrLocalPath.empty()) return nullptr;

    FILE* fp = OpenWin32ReadBinary(utf8OrLocalPath);
    if (!fp) return nullptr;

    if (::_fseeki64(fp, 0, SEEK_END) != 0) {
        std::fclose(fp);
        return nullptr;
    }
    const long long fileLen = ::_ftelli64(fp);
    if (fileLen <= 0 || fileLen > 0x7FFFFFFFLL || ::_fseeki64(fp, 0, SEEK_SET) != 0) {
        std::fclose(fp);
        return nullptr;
    }

    const size_t   rawLen = static_cast<size_t>(fileLen);
    unsigned char* buf    = new unsigned char[rawLen + kBtDecryptHeaderSize + 1u];
    const size_t   nRead  = std::fread(buf, 1u, rawLen, fp);
    std::fclose(fp);
    if (nRead != rawLen) {
        delete[] buf;
        return nullptr;
    }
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
        if (!isAbs && resolved.empty()) {
            return nullptr;
        }
        fullPath = resolved.empty() ? compatNorm : resolved;
#if defined(_WIN32)
        buffer = ReadRawBinaryWin32(fullPath, &rawSize);
        if (!buffer && fullPath != compatNorm && isAbs) {
            buffer = ReadRawBinaryWin32(compatNorm, &rawSize);
        }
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

    if (!buffer || rawSize == 0) {
        delete[] buffer;
        return nullptr;
    }

    if (rawSize >= 4 && rawSize < kBtDecryptHeaderSize &&
        readLE<uint32_t>(buffer) == kBtDecryptMagic) {
        DecryptResult diag;
        diag.status            = DecryptStatus::TruncatedHeader;
        diag.magic             = kBtDecryptMagic;
        diag.actualPayloadSize = 0;
        diag.message           = "Truncated 0xFEFEFEFE header (< 32 bytes)";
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

    if (rawSize >= 148u && buffer[0] == 'D' && buffer[1] == 'D' && buffer[2] == 'S' && buffer[3] == ' ') {
        std::vector<uint8_t> ddsVec(buffer, buffer + rawSize);
        TranscodeBc7DdsToPvr3IfNeeded(ddsVec);
        if (ddsVec.size() != static_cast<size_t>(rawSize) ||
            std::memcmp(ddsVec.data(), "PVR\x03", 4) == 0) {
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
    (void)filePath;
    (void)outDiag;
    return nullptr;
#endif
}

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
} // namespace assets
} // namespace gclient

#if defined(_WIN32)
#include "platform/win32/FileUtils-win32.h"
#elif defined(__linux__) && __has_include("platform/linux/FileUtils-linux.h")
#include "platform/linux/FileUtils-linux.h"
#endif

namespace gclient {
namespace assets {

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
    size_t operator()(std::string_view sv) const noexcept {
        return std::hash<std::string_view>{}(sv);
    }
    size_t operator()(const std::string& s) const noexcept {
        return std::hash<std::string_view>{}(s);
    }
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
            const auto prevPaths = prev->getOriginalSearchPaths();
            const auto prevWrite = prev->getWritablePath();
            if (!prevPaths.empty()) setSearchPaths(prevPaths);
            if (!prevWrite.empty()) setWritablePath(prevWrite);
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

    bool createDirectories(std::string_view dirPath) const override {
        const bool ok = BtPlatformFileUtilsBase::createDirectories(dirPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool writeToFile(const ax::ValueMap& dict, std::string_view fullPath) const override {
        const bool ok = BtPlatformFileUtilsBase::writeToFile(dict, fullPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool writeStringToFile(std::string_view dataStr, std::string_view fullPath) const override {
        const bool ok = BtPlatformFileUtilsBase::writeStringToFile(dataStr, fullPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool writeDataToFile(const ax::Data& data, std::string_view fullPath) const override {
        const bool ok = BtPlatformFileUtilsBase::writeDataToFile(data, fullPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool writeValueMapToFile(const ax::ValueMap& dict, std::string_view fullPath) const override {
        const bool ok = BtPlatformFileUtilsBase::writeValueMapToFile(dict, fullPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool writeValueVectorToFile(const ax::ValueVector& vecData, std::string_view fullPath) const override {
        const bool ok = BtPlatformFileUtilsBase::writeValueVectorToFile(vecData, fullPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool removeFile(std::string_view filepath) const override {
        const bool ok = BtPlatformFileUtilsBase::removeFile(filepath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool removeDirectory(std::string_view dirPath) const override {
        const bool ok = BtPlatformFileUtilsBase::removeDirectory(dirPath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool renameFile(std::string_view path, std::string_view oldname, std::string_view name) const override {
        const bool ok = BtPlatformFileUtilsBase::renameFile(path, oldname, name);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool renameFile(std::string_view oldfullpath, std::string_view newfullpath) const override {
        const bool ok = BtPlatformFileUtilsBase::renameFile(oldfullpath, newfullpath);
        if (ok) invalidateOnMutation();
        return ok;
    }

    bool isFileExistInternal(std::string_view strFilePath) const override {
        if (IsPakVirtualPath(strFilePath)) {
            return FindInMountedPaks(strFilePath);
        }
#if defined(_WIN32)
        return BtPlatformFileUtilsBase::isFileExistInternal(strFilePath);
#else
        if (strFilePath.empty()) return false;
        std::string full = (strFilePath[0] == '/') ? std::string(strFilePath) : (_defaultResRootPath + std::string(strFilePath));
        struct stat sts {};
        return (::stat(full.c_str(), &sts) == 0 && S_ISREG(sts.st_mode));
#endif
    }

    std::string fullPathForFilename(std::string_view filename) const override {
        if (filename.empty()) return {};
        if (IsPakVirtualPath(filename)) {
            std::string canonicalPakPath;
            if (FindInMountedPaks(filename, nullptr, &canonicalPakPath) && !canonicalPakPath.empty()) {
                std::string vpath(gclient::pak::kPakUriPrefix);
                vpath.append(canonicalPakPath);
                return vpath;
            }
            return std::string(filename);
        }
        auto extractConvertibleTexStem = [](std::string_view p, std::string_view& outStem) noexcept -> bool {
            if (gclient::common::endsWithAsciiCI(p, ".pvr.ccz")) {
                outStem = p.substr(0, p.size() - 8);
                return true;
            }
            if (gclient::common::endsWithAsciiCI(p, ".pkm") ||
                gclient::common::endsWithAsciiCI(p, ".pvr") ||
                gclient::common::endsWithAsciiCI(p, ".png")) {
                outStem = p.substr(0, p.size() - 4);
                return true;
            }
            return false;
        };

        if (isAbsolutePath(filename)) {
            if (this->isFileExistInternal(filename)) {
                return std::string(filename);
            }
            std::string_view absStem;
            if (extractConvertibleTexStem(filename, absStem)) {
                for (const char* ext : {".png", ".dds", ".webp"}) {
                    if (gclient::common::endsWithAsciiCI(filename, ext)) continue;
                    std::string alt(absStem);
                    alt.append(ext);
                    if (this->isFileExistInternal(alt)) {
                        return alt;
                    }
                }
            }
            return std::string(filename);
        }

        std::shared_ptr<const SearchPathSnapshot> snap;
        {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            ensureSearchPathsSyncedLocked();

            if (auto hitIt = _fullPathCache.find(filename); hitIt != _fullPathCache.end()) {
                return hitIt->second;
            }
            if (m_missingRelPathCache.find(filename) != m_missingRelPathCache.end()) {
                return {};
            }
            snap = m_searchSnapshot;
        }

        const bool hasDotDot = (filename.find("..") != std::string_view::npos);
        const bool isLua = gclient::common::endsWithAsciiCI(filename, ".lua");
        const bool isDb  = gclient::common::endsWithAsciiCI(filename, ".db");
        auto dirEndsWith = [](std::string_view p, std::string_view seg) noexcept {
            while (!p.empty() && (p.back() == '/' || p.back() == '\\')) p.remove_suffix(1);
            if (p.size() <= seg.size()) return false;
            const char sep = p[p.size() - seg.size() - 1];
            if (sep != '/' && sep != '\\') return false;
            return gclient::common::endsWithAsciiCI(p, seg);
        };
        std::string resolved;
        if (snap) {
            for (size_t i = 0; i < snap->paths.size(); ++i) {
                if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) {
                    continue;
                }
                const std::string& sp = snap->paths[i];
                if (!hasDotDot && !isLua && dirEndsWith(sp, "scripts")) {
                    continue;
                }
                if (!hasDotDot && !isDb && dirEndsWith(sp, "database")) {
                    continue;
                }
                resolved = this->getPathForFilename(filename, sp);
                if (!resolved.empty()) {
                    std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
                    if (m_searchSnapshot == snap) {
                        _fullPathCache.emplace(filename, resolved);
                    }
                    return resolved;
                }
            }

            std::string_view relStem;
            if (extractConvertibleTexStem(filename, relStem)) {
                for (const char* ext : {".png", ".dds", ".webp"}) {
                    if (gclient::common::endsWithAsciiCI(filename, ext)) continue;
                    std::string altRel(relStem);
                    altRel.append(ext);
                    for (size_t i = 0; i < snap->paths.size(); ++i) {
                        if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) continue;
                        const std::string& sp = snap->paths[i];
                        if (!hasDotDot && (dirEndsWith(sp, "scripts") || dirEndsWith(sp, "database"))) continue;
                        resolved = this->getPathForFilename(altRel, sp);
                        if (!resolved.empty()) {
                            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
                            if (m_searchSnapshot == snap) {
                                _fullPathCache.emplace(filename, resolved);
                            }
                            return resolved;
                        }
                    }
                }
            }

            if (gclient::common::startsWithAsciiCI(filename, "publicSource/") ||
                gclient::common::startsWithAsciiCI(filename, "uiSource/") ||
                gclient::common::startsWithAsciiCI(filename, "uiSourcePkg/")) {
                std::string jsonPrefixed = "jsonUI/";
                jsonPrefixed.append(filename);
                for (size_t i = 0; i < snap->paths.size(); ++i) {
                    if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) continue;
                    const std::string& sp = snap->paths[i];
                    if (!hasDotDot && (dirEndsWith(sp, "scripts") || dirEndsWith(sp, "database"))) continue;
                    resolved = this->getPathForFilename(jsonPrefixed, sp);
                    if (!resolved.empty()) {
                        std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
                        if (m_searchSnapshot == snap) {
                            _fullPathCache.emplace(filename, resolved);
                        }
                        return resolved;
                    }
                }
            }
        }

        std::string canonicalPakPath;
        if (FindInMountedPaks(filename, nullptr, &canonicalPakPath)) {
            std::string vpath(gclient::pak::kPakUriPrefix);
            vpath.append(!canonicalPakPath.empty() ? canonicalPakPath : gclient::pak::normalizePakKey(filename));
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            if (m_searchSnapshot == snap) {
                _fullPathCache.emplace(filename, vpath);
            }
            return vpath;
        }

        {
            std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
            if (m_searchSnapshot == snap) {
                if (m_missingRelPathCache.size() >= kMaxNegativeRelCacheEntries) {
                    m_missingRelPathCache.clear();
                }
                m_missingRelPathCache.emplace(filename);
            }
        }
        if (isPopupNotify()) {
            AXLOGD("fullPathForFilename: No file found at {}. Possible missing file.", filename);
        }
        return {};
    }

    ax::FileUtils::Status getContents(std::string_view filename,
                                      ax::ResizableBuffer* buffer) const override {
        PumpStartupKeepalive();
        auto tryDecryptInPlace = [&](std::string_view fnameView) {
            if (buffer && buffer->buffer() != nullptr && buffer->size() >= 16u) {
                auto*  raw = static_cast<uint8_t*>(buffer->buffer());
                size_t sz  = buffer->size();
                if (IsBtEncryptedBuffer(raw, sz)) {
                    const std::string fname(fnameView);
                    if (DecryptBuffer(raw, &sz, fname.c_str(), nullptr)) {
                        buffer->resize(sz);
                    }
                }
            }
        };

        if (IsPakVirtualPath(filename)) {
            std::vector<uint8_t> bytes;
            if (FindInMountedPaks(filename, &bytes) && buffer) {
                buffer->resize(bytes.size());
                if (!bytes.empty() && buffer->buffer() != nullptr) {
                    std::memcpy(buffer->buffer(), bytes.data(), bytes.size());
                }
                tryDecryptInPlace(filename);
                return ax::FileUtils::Status::OK;
            }
            return ax::FileUtils::Status::NotExists;
        }

        const auto st = BtPlatformFileUtilsBase::getContents(filename, buffer);
        if (st == ax::FileUtils::Status::OK) {
            tryDecryptInPlace(filename);
            if (buffer && buffer->buffer() != nullptr && buffer->size() >= 148u) {
                const auto* raw = static_cast<const uint8_t*>(buffer->buffer());
                if (raw[0] == 'D' && raw[1] == 'D' && raw[2] == 'S' && raw[3] == ' ') {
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
        std::vector<uint8_t> pakBytes;
        if (FindInMountedPaks(filename, &pakBytes) && buffer) {
            buffer->resize(pakBytes.size());
            if (!pakBytes.empty() && buffer->buffer() != nullptr) {
                std::memcpy(buffer->buffer(), pakBytes.data(), pakBytes.size());
            }
            tryDecryptInPlace(filename);
            return ax::FileUtils::Status::OK;
        }
        return st;
    }

private:
    void invalidateOnMutation() const {
        std::lock_guard<std::mutex> lock(m_lookupCacheMutex);
        invalidateLookupCachesLocked(true);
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
        if (m_searchSnapshot &&
            m_searchSnapshot->paths == _searchPathArray &&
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
            std::string_view sp = nextSnap->paths[i];
            if (sp.empty()) {
                nextSnap->usable[i] = 1u;
                continue;
            }
            while (sp.size() > 1 && (sp.back() == '/' || sp.back() == '\\')) {
                if (sp.size() == 3 && sp[1] == ':') break;
                sp.remove_suffix(1);
            }
            std::error_code ec;
            const std::filesystem::path spFs = gclient::utf8::utf8ToFsPath(sp);
            const std::filesystem::file_status st = std::filesystem::status(spFs, ec);
            if (st.type() == std::filesystem::file_type::not_found) {
                nextSnap->usable[i] = 0u;
                continue;
            }
            if (ec) {
                nextSnap->usable[i] = 1u;
                continue;
            }
            if (st.type() != std::filesystem::file_type::directory) {
                nextSnap->usable[i] = 0u;
                continue;
            }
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
#endif

bool MountAssetPak(const std::string& pakPath) {
    auto pak = std::make_shared<gclient::pak::KestrelAssetPak>();
    if (!pak->open(pakPath)) {
        return false;
    }
    const uint32_t entries = pak->entryCount();
    {
        std::lock_guard<std::mutex> lock(g_mountedAssetPaksMutex);
        g_mountedAssetPaks.push_back(std::move(pak));
    }
    BumpAssetLookupEpoch();
    const std::string msg = "Mounted KPAK100 asset pack '" + pakPath + "' (" +
                            std::to_string(entries) + " entries)";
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

void InstallBtDecryptHook(cocos2d::CCFileUtils* fileUtils) {
    WarnIfKeysMissingOnce();
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    cocos2d::CCFileUtils* fu = fileUtils ? fileUtils : ax::FileUtils::getInstance();
    if (!fu) {
        LogMessage("ERROR",
                   "InstallBtDecryptHook called before CCFileUtils::sharedFileUtils() is ready");
        return;
    }
    if (dynamic_cast<BtDecryptFileUtils*>(fu) != nullptr) {
        return;
    }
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

} // namespace assets
} // namespace gclient

bool bt_decrypt(unsigned char* data, unsigned long* size) {
    if (data == nullptr || size == nullptr) return false;
    size_t     sz = static_cast<size_t>(*size);
    const bool ok = gclient::assets::DecryptBuffer(data, &sz, nullptr, nullptr);
    if (ok) *size = static_cast<unsigned long>(sz);
    return ok;
}

bool bt_decrypt_u64(uint8_t* data, uint64_t* size) {
    if (data == nullptr || size == nullptr || *size > 0xFFFFFFFFull) return false;
    size_t     sz = static_cast<size_t>(*size);
    const bool ok = gclient::assets::DecryptBuffer(data, &sz, nullptr, nullptr);
    if (ok) *size = static_cast<uint64_t>(sz);
    return ok;
}

uint32_t decrypt_basic(uint8_t* data, int totalSize) {
    return (totalSize < 0)
               ? 3u
               : gclient::assets::DecryptBasic(data, static_cast<uint32_t>(totalSize), nullptr);
}
