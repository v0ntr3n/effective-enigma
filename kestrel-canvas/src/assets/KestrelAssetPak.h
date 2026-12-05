#pragma once
// ============================================================================
// KestrelAssetPak.h
// Zero-Syscall Memory-Mapped O(1) Asset Pack Reader (`KPAK100`)
// Supports BC7 DX10 `.dds` transparent texture resolution (`.png`/`.pvr.ccz`/
// `.pkm` -> `.dds`) and Zstd decompression for Kestrel Canvas (Axmol v2.11.5).
// ============================================================================

#include <cctype>
#include <cstdint>
#include <cstring>
#include <string>
#include <string_view>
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
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#endif

#if defined(GCLIENT_ENABLE_ZSTD)
#include <zstd.h>
#endif

namespace gclient::pak {

inline constexpr char     kPakMagic[8]      = {'K', 'P', 'A', 'K', '1', '0', '0', '\0'};
inline constexpr uint32_t kPakVersion       = 1u;
inline constexpr uint8_t  kCodecRaw         = 0u;
inline constexpr uint8_t  kCodecZstd        = 1u;
inline constexpr uint8_t  kKindGeneric      = 0u;
inline constexpr uint8_t  kKindDdsBc7       = 1u;
inline constexpr std::string_view kPakUriPrefix = "kpak://";

#pragma pack(push, 1)
struct PakHeader {
    char     magic[8];
    uint32_t version;
    uint32_t flags;
    uint32_t bucketCount;   // Power of 2
    uint32_t entryCount;
    uint64_t bucketsOffset;
    uint64_t pathsOffset;
    uint64_t blobsOffset;
    uint64_t totalBytes;
    uint8_t  reserved[8];
};

struct PakBucket {
    uint64_t hash;          // 0 == empty; non-zero 64-bit FNV-1a (ASCII lowercase)
    uint32_t pathOff;       // relative to pathsOffset
    uint32_t pathLen;
    uint64_t blobOff;       // relative to blobsOffset
    uint32_t compLen;
    uint32_t origLen;
    uint8_t  codec;         // 0 = Raw, 1 = Zstd
    uint8_t  kind;          // 0 = Generic, 1 = DdsBc7
    uint8_t  reserved[6];
};
#pragma pack(pop)

static_assert(sizeof(PakHeader) == 64, "PakHeader must be 64 bytes");
static_assert(sizeof(PakBucket) == 40, "PakBucket must be 40 bytes");

inline constexpr uint64_t fnv1a64Lower(std::string_view sv) noexcept {
    uint64_t h = 14695981039346656037ull;
    for (unsigned char c : sv) {
        if (c >= 'A' && c <= 'Z') c = static_cast<unsigned char>(c - 'A' + 'a');
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    return (h == 0ull) ? 1ull : h;
}

inline bool asciiEqualsIgnoreCase(std::string_view a, std::string_view b) noexcept {
    if (a.size() != b.size()) return false;
    for (size_t i = 0; i < a.size(); ++i) {
        unsigned char ca = static_cast<unsigned char>(a[i]);
        unsigned char cb = static_cast<unsigned char>(b[i]);
        if (ca >= 'A' && ca <= 'Z') ca = static_cast<unsigned char>(ca - 'A' + 'a');
        if (cb >= 'A' && cb <= 'Z') cb = static_cast<unsigned char>(cb - 'A' + 'a');
        if (ca != cb) return false;
    }
    return true;
}

inline bool asciiEndsWithIgnoreCase(std::string_view s, std::string_view suffix) noexcept {
    if (s.size() < suffix.size()) return false;
    return asciiEqualsIgnoreCase(s.substr(s.size() - suffix.size()), suffix);
}

inline std::string normalizePakKey(std::string_view raw) {
    if (raw.size() >= kPakUriPrefix.size() &&
        asciiEqualsIgnoreCase(raw.substr(0, kPakUriPrefix.size()), kPakUriPrefix)) {
        raw.remove_prefix(kPakUriPrefix.size());
    }
    while (raw.size() >= 2 && raw[0] == '.' && (raw[1] == '/' || raw[1] == '\\')) {
        raw.remove_prefix(2);
    }
    while (!raw.empty() && (raw[0] == '/' || raw[0] == '\\')) {
        raw.remove_prefix(1);
    }
    std::string out;
    out.reserve(raw.size());
    bool prevSlash = false;
    for (char c : raw) {
        if (c == '\\') c = '/';
        if (c == '/') {
            if (prevSlash || out.empty()) continue;
            prevSlash = true;
            out.push_back('/');
        } else {
            prevSlash = false;
            out.push_back(c);
        }
    }
    while (!out.empty() && out.back() == '/') out.pop_back();
    return out;
}

struct PakEntryView {
    const uint8_t* data    = nullptr;
    uint32_t       compLen = 0;
    uint32_t       origLen = 0;
    uint8_t        codec   = kCodecRaw;
    uint8_t        kind    = kKindGeneric;
};

class KestrelAssetPak {
public:
    KestrelAssetPak() = default;
    ~KestrelAssetPak() { close(); }

    KestrelAssetPak(const KestrelAssetPak&) = delete;
    KestrelAssetPak& operator=(const KestrelAssetPak&) = delete;

    bool open(const std::string& pakPath) noexcept {
        close();
#if defined(_WIN32)
        int wlen = MultiByteToWideChar(CP_UTF8, 0, pakPath.c_str(), -1, nullptr, 0);
        if (wlen <= 0) return false;
        std::wstring wpath(static_cast<size_t>(wlen), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, pakPath.c_str(), -1, wpath.data(), wlen);
        HANDLE hFile = CreateFileW(wpath.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr,
                                   OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
        if (hFile == INVALID_HANDLE_VALUE) return false;
        LARGE_INTEGER fsz{};
        if (!GetFileSizeEx(hFile, &fsz) || fsz.QuadPart < static_cast<LONGLONG>(sizeof(PakHeader))) {
            CloseHandle(hFile);
            return false;
        }
        HANDLE hMap = CreateFileMappingW(hFile, nullptr, PAGE_READONLY, 0, 0, nullptr);
        if (!hMap) {
            CloseHandle(hFile);
            return false;
        }
        const void* view = MapViewOfFile(hMap, FILE_MAP_READ, 0, 0, 0);
        if (!view) {
            CloseHandle(hMap);
            CloseHandle(hFile);
            return false;
        }
        m_fileHandle = hFile;
        m_mapHandle  = hMap;
        m_base       = static_cast<const uint8_t*>(view);
        m_fileSize   = static_cast<size_t>(fsz.QuadPart);
#else
        int fd = ::open(pakPath.c_str(), O_RDONLY);
        if (fd < 0) return false;
        struct stat st{};
        if (::fstat(fd, &st) != 0 || st.st_size < static_cast<off_t>(sizeof(PakHeader))) {
            ::close(fd);
            return false;
        }
        void* view = ::mmap(nullptr, static_cast<size_t>(st.st_size), PROT_READ, MAP_PRIVATE, fd, 0);
        ::close(fd);
        if (view == MAP_FAILED) return false;
        m_base     = static_cast<const uint8_t*>(view);
        m_fileSize = static_cast<size_t>(st.st_size);
#endif
        if (!validateHeader()) {
            close();
            return false;
        }
        return true;
    }

    void close() noexcept {
        if (m_base) {
#if defined(_WIN32)
            UnmapViewOfFile(m_base);
            if (m_mapHandle)  CloseHandle(m_mapHandle);
            if (m_fileHandle) CloseHandle(m_fileHandle);
            m_mapHandle  = nullptr;
            m_fileHandle = nullptr;
#else
            ::munmap(const_cast<uint8_t*>(m_base), m_fileSize);
#endif
            m_base     = nullptr;
            m_fileSize = 0;
        }
        m_header  = nullptr;
        m_buckets = nullptr;
        m_paths   = nullptr;
        m_blobs   = nullptr;
    }

    bool isOpen() const noexcept { return m_base != nullptr && m_header != nullptr; }
    uint32_t entryCount() const noexcept { return m_header ? m_header->entryCount : 0u; }

    // Exact key lookup, plus transparent BC7 `.dds` fallback for `.png`, `.pvr.ccz`, `.pkm`.
    bool find(std::string_view rawKey, PakEntryView& outView) const {
        if (!isOpen() || rawKey.empty()) return false;
        const std::string key = normalizePakKey(rawKey);
        if (key.empty()) return false;

        if (findExact(key, outView)) return true;

        // Strip leading "Resources/" if present and retry
        std::string_view stripped(key);
        if (stripped.size() > 10 && asciiEqualsIgnoreCase(stripped.substr(0, 10), "Resources/")) {
            stripped.remove_prefix(10);
            if (findExact(stripped, outView)) return true;
        }

        // Transparent BC7 `.dds` lookup when caller requests `.png` / `.pvr.ccz` / `.pkm`
        auto tryDdsStem = [&](std::string_view k) -> bool {
            std::string_view stem;
            if (asciiEndsWithIgnoreCase(k, ".png")) {
                stem = k.substr(0, k.size() - 4);
            } else if (asciiEndsWithIgnoreCase(k, ".pvr.ccz")) {
                stem = k.substr(0, k.size() - 8);
            } else if (asciiEndsWithIgnoreCase(k, ".pkm")) {
                stem = k.substr(0, k.size() - 4);
            } else {
                return false;
            }
            std::string ddsKey;
            ddsKey.reserve(stem.size() + 4);
            ddsKey.append(stem);
            ddsKey.append(".dds");
            return findExact(ddsKey, outView);
        };

        if (tryDdsStem(key)) return true;
        if (stripped.size() != key.size() && tryDdsStem(stripped)) return true;
        // Also try with "res/" prefix when game passes relative path under res/
        if (!(stripped.size() > 4 && asciiEqualsIgnoreCase(stripped.substr(0, 4), "res/"))) {
            std::string withRes = "res/";
            withRes.append(stripped);
            if (findExact(withRes, outView)) return true;
            if (tryDdsStem(withRes)) return true;
        }
        return false;
    }

    // Reads & decompresses (if Zstd) the entry into `outBytes`.
    bool readBytes(std::string_view rawKey, std::vector<uint8_t>& outBytes) const {
        PakEntryView view{};
        if (!find(rawKey, view)) return false;
        outBytes.resize(view.origLen);
        if (view.origLen == 0) return true;
        if (view.codec == kCodecRaw) {
            if (view.compLen != view.origLen) return false;
            std::memcpy(outBytes.data(), view.data, view.origLen);
            return true;
        }
        if (view.codec == kCodecZstd) {
#if defined(GCLIENT_ENABLE_ZSTD)
            const size_t rc = ZSTD_decompress(outBytes.data(), view.origLen, view.data, view.compLen);
            return !ZSTD_isError(rc) && rc == view.origLen;
#else
            return false;
#endif
        }
        return false;
    }

private:
    bool validateHeader() noexcept {
        const auto* hdr = reinterpret_cast<const PakHeader*>(m_base);
        if (std::memcmp(hdr->magic, kPakMagic, 8) != 0) return false;
        if (hdr->version != kPakVersion) return false;
        if (hdr->bucketCount == 0 || (hdr->bucketCount & (hdr->bucketCount - 1)) != 0) return false;
        if (hdr->totalBytes > m_fileSize) return false;
        const uint64_t bucketsEnd = hdr->bucketsOffset + static_cast<uint64_t>(hdr->bucketCount) * sizeof(PakBucket);
        if (bucketsEnd > hdr->pathsOffset || hdr->pathsOffset > hdr->blobsOffset || hdr->blobsOffset > m_fileSize) {
            return false;
        }
        m_header    = hdr;
        m_buckets   = reinterpret_cast<const PakBucket*>(m_base + hdr->bucketsOffset);
        m_paths     = reinterpret_cast<const char*>(m_base + hdr->pathsOffset);
        m_pathsSize = static_cast<size_t>(hdr->blobsOffset - hdr->pathsOffset);
        m_blobs     = m_base + hdr->blobsOffset;
        m_blobsSize = static_cast<size_t>(hdr->totalBytes - hdr->blobsOffset);
        return true;
    }

    bool findExact(std::string_view key, PakEntryView& outView) const noexcept {
        const uint64_t h    = fnv1a64Lower(key);
        const uint32_t mask = m_header->bucketCount - 1u;
        uint32_t       slot = static_cast<uint32_t>(h) & mask;
        for (uint32_t probe = 0; probe < m_header->bucketCount; ++probe) {
            const PakBucket& b = m_buckets[slot];
            if (b.hash == 0ull) return false;
            if (b.hash == h && b.pathLen == key.size() &&
                static_cast<size_t>(b.pathOff) + b.pathLen <= m_pathsSize) {
                std::string_view cand(m_paths + b.pathOff, b.pathLen);
                if (asciiEqualsIgnoreCase(cand, key)) {
                    if (b.blobOff + b.compLen > m_blobsSize) return false;
                    outView.data    = m_blobs + b.blobOff;
                    outView.compLen = b.compLen;
                    outView.origLen = b.origLen;
                    outView.codec   = b.codec;
                    outView.kind    = b.kind;
                    return true;
                }
            }
            slot = (slot + 1u) & mask;
        }
        return false;
    }

#if defined(_WIN32)
    HANDLE m_fileHandle = nullptr;
    HANDLE m_mapHandle  = nullptr;
#endif
    const uint8_t*   m_base      = nullptr;
    size_t           m_fileSize  = 0;
    const PakHeader* m_header    = nullptr;
    const PakBucket* m_buckets   = nullptr;
    const char*      m_paths     = nullptr;
    size_t           m_pathsSize = 0;
    const uint8_t*   m_blobs     = nullptr;
    size_t           m_blobsSize = 0;
};

} // namespace gclient::pak
