#pragma once
// ============================================================================
// KestrelScriptVFS.h
// Zero-Syscall Memory-Mapped O(1) LuaJIT Bytecode + i18n String Bundle VFS
// Supports both Win32 (CreateFileW / CreateFileMappingW / MapViewOfFile) and
// POSIX (open / fstat / mmap) for Kestrel-Canvas Axmol v2.11.5 x64.
// ============================================================================

#include <cstdint>
#include <cstring>
#include <optional>
#include <string>
#include <string_view>

#if defined(_WIN32)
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

extern "C" {
#include "lauxlib.h"
#include "lua.h"
}

namespace gclient::vfs {

inline constexpr char kVfsMagic[8] = {'K', 'S', 'V', 'F', 'S', '1', '0', '0'};
inline constexpr uint32_t kVfsVersion = 1u;

#pragma pack(push, 1)
struct VfsHeader {
    char     magic[8];
    uint32_t version;
    uint32_t flags;
    uint32_t modBucketCount;   // Power of 2
    uint32_t modEntryCount;
    uint32_t i18nBucketCount;  // Power of 2
    uint32_t i18nEntryCount;
    uint64_t modBucketsOffset;
    uint64_t i18nBucketsOffset;
    uint64_t blobOffset;
    uint64_t totalBytes;
};

struct VfsModuleBucket {
    uint64_t hash;      // 0 == empty slot; non-zero 64-bit FNV-1a
    uint32_t keyOff;    // normalized key ("bootstrap/Bootstrap")
    uint32_t keyLen;
    uint32_t chunkOff;  // chunk label ("@bootstrap/Bootstrap.lua")
    uint32_t chunkLen;
    uint32_t dataOff;   // LuaJIT 2.1 bytecode or source payload
    uint32_t dataLen;
};

struct VfsI18nBucket {
    uint64_t hash;      // 0 == empty slot; FNV-1a(locale + '\0' + key)
    uint32_t locOff;
    uint16_t locLen;
    uint16_t reserved;
    uint32_t keyOff;
    uint32_t keyLen;
    uint32_t valOff;
    uint32_t valLen;
};
#pragma pack(pop)

static_assert(sizeof(VfsHeader) == 64, "VfsHeader must be 64 bytes");
static_assert(sizeof(VfsModuleBucket) == 32, "VfsModuleBucket must be 32 bytes");
static_assert(sizeof(VfsI18nBucket) == 32, "VfsI18nBucket must be 32 bytes");

inline constexpr uint64_t fnv1a64(std::string_view sv) noexcept {
    uint64_t h = 14695981039346656037ull;
    for (unsigned char c : sv) {
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    return (h == 0ull) ? 1ull : h;
}

inline constexpr uint64_t fnv1a64Pair(std::string_view a, std::string_view b) noexcept {
    uint64_t h = 14695981039346656037ull;
    for (unsigned char c : a) {
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    h ^= 0xffull;
    h *= 1099511628211ull;
    for (unsigned char c : b) {
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    return (h == 0ull) ? 1ull : h;
}

// Fast stack-allocated module key normalizer:
// Converts '\\' -> '/', '.' -> '/' (after stripping trailing ".lua"), strips leading "./", "/", and "scripts/".
inline size_t normalizeModuleKeyToBuf(std::string_view raw, char* outBuf, size_t cap, bool convertDots) noexcept {
    if (raw.empty() || cap == 0) return 0;

    while (raw.size() >= 2 && raw[0] == '.' && (raw[1] == '/' || raw[1] == '\\')) {
        raw.remove_prefix(2);
    }
    while (!raw.empty() && (raw[0] == '/' || raw[0] == '\\')) {
        raw.remove_prefix(1);
    }
    if (raw.size() > 4) {
        std::string_view tail = raw.substr(raw.size() - 4);
        if ((tail[0] == '.') &&
            (tail[1] == 'l' || tail[1] == 'L') &&
            (tail[2] == 'u' || tail[2] == 'U') &&
            (tail[3] == 'a' || tail[3] == 'A')) {
            raw.remove_suffix(4);
        }
    }

    size_t len = 0;
    bool prevSlash = false;
    for (size_t i = 0; i < raw.size() && len < cap; ++i) {
        char c = raw[i];
        if (c == '\\' || (convertDots && c == '.')) c = '/';
        if (c == '/') {
            if (prevSlash || len == 0) continue;
            prevSlash = true;
            outBuf[len++] = '/';
        } else {
            prevSlash = false;
            outBuf[len++] = c;
        }
    }
    while (len > 0 && outBuf[len - 1] == '/') --len;

    std::string_view cur(outBuf, len);
    if (cur.size() > 10 && cur.substr(0, 10) == "Resources/") {
        std::memmove(outBuf, outBuf + 10, len - 10);
        len -= 10;
        cur = std::string_view(outBuf, len);
    }
    if (cur.size() > 8 && cur.substr(0, 8) == "scripts/") {
        std::memmove(outBuf, outBuf + 8, len - 8);
        len -= 8;
    }
    return len;
}

struct ModuleView {
    std::string_view key;
    std::string_view chunkName;  // NUL-terminated inside VFS blob
    const char*      data = nullptr;
    uint32_t         size = 0;
};

class KestrelScriptVFS {
public:
    KestrelScriptVFS() = default;
    ~KestrelScriptVFS() { close(); }

    KestrelScriptVFS(const KestrelScriptVFS&) = delete;
    KestrelScriptVFS& operator=(const KestrelScriptVFS&) = delete;

    bool open(const std::string& vfsPath) noexcept {
        close();
#if defined(_WIN32)
        int wlen = MultiByteToWideChar(CP_UTF8, 0, vfsPath.c_str(), -1, nullptr, 0);
        if (wlen <= 0) return false;
        std::wstring wpath(static_cast<size_t>(wlen), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, vfsPath.c_str(), -1, wpath.data(), wlen);
        ++m_mountOpenSyscalls;
        HANDLE hFile = CreateFileW(wpath.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr,
                                   OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
        if (hFile == INVALID_HANDLE_VALUE) return false;
        LARGE_INTEGER fsz{};
        ++m_mountStatSyscalls;
        if (!GetFileSizeEx(hFile, &fsz) || fsz.QuadPart < static_cast<LONGLONG>(sizeof(VfsHeader))) {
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
        m_winFile = hFile;
        m_winMap  = hMap;
        m_base    = static_cast<const uint8_t*>(view);
        m_size    = static_cast<size_t>(fsz.QuadPart);
#else
        ++m_mountOpenSyscalls;
        int fd = ::open(vfsPath.c_str(), O_RDONLY | O_CLOEXEC);
        if (fd < 0) return false;
        struct stat st {};
        ++m_mountStatSyscalls;
        if (::fstat(fd, &st) != 0 || st.st_size < static_cast<off_t>(sizeof(VfsHeader))) {
            ::close(fd);
            return false;
        }
        void* mapped = ::mmap(nullptr, static_cast<size_t>(st.st_size), PROT_READ, MAP_PRIVATE, fd, 0);
        if (mapped == MAP_FAILED) {
            ::close(fd);
            return false;
        }
        m_fd   = fd;
        m_base = static_cast<const uint8_t*>(mapped);
        m_size = static_cast<size_t>(st.st_size);
#endif
        if (!validateHeader()) {
            close();
            return false;
        }
        return true;
    }

    void close() noexcept {
#if defined(_WIN32)
        if (m_base) UnmapViewOfFile(m_base);
        if (m_winMap) CloseHandle(m_winMap);
        if (m_winFile != INVALID_HANDLE_VALUE) CloseHandle(m_winFile);
        m_winMap  = nullptr;
        m_winFile = INVALID_HANDLE_VALUE;
#else
        if (m_base && m_size > 0) {
            ::munmap(const_cast<uint8_t*>(m_base), m_size);
        }
        if (m_fd >= 0) {
            ::close(m_fd);
            m_fd = -1;
        }
#endif
        m_base        = nullptr;
        m_size        = 0;
        m_hdr         = nullptr;
        m_modBuckets  = nullptr;
        m_i18nBuckets = nullptr;
    }

    bool isOpen() const noexcept { return m_hdr != nullptr; }
    uint32_t moduleCount() const noexcept { return m_hdr ? m_hdr->modEntryCount : 0u; }
    uint32_t i18nCount() const noexcept { return m_hdr ? m_hdr->i18nEntryCount : 0u; }
    size_t mappedBytes() const noexcept { return m_size; }
    uint64_t mountOpenSyscalls() const noexcept { return m_mountOpenSyscalls; }
    uint64_t mountStatSyscalls() const noexcept { return m_mountStatSyscalls; }
    uint64_t moduleHits() const noexcept { return m_moduleHits; }
    uint64_t i18nHits() const noexcept { return m_i18nHits; }

    std::optional<ModuleView> lookupNormalizedKey(std::string_view normKey) const noexcept {
        if (!m_hdr || m_hdr->modBucketCount == 0 || normKey.empty()) return std::nullopt;
        const uint64_t h = fnv1a64(normKey);
        const uint32_t mask = m_hdr->modBucketCount - 1u;
        uint32_t idx = static_cast<uint32_t>(h) & mask;
        for (uint32_t step = 0; step < m_hdr->modBucketCount; ++step) {
            const VfsModuleBucket& b = m_modBuckets[idx];
            if (b.hash == 0ull) return std::nullopt;
            if (b.hash == h && b.keyLen == normKey.size()) {
                if (b.keyOff > m_size || b.keyLen > m_size - b.keyOff ||
                    b.chunkOff > m_size || b.chunkLen > m_size - b.chunkOff ||
                    b.dataOff > m_size || b.dataLen > m_size - b.dataOff) {
                    return std::nullopt;
                }
                const char* kPtr = reinterpret_cast<const char*>(m_base + b.keyOff);
                if (std::memcmp(kPtr, normKey.data(), b.keyLen) == 0) {
                    ++m_moduleHits;
                    return ModuleView{
                        std::string_view(kPtr, b.keyLen),
                        std::string_view(reinterpret_cast<const char*>(m_base + b.chunkOff), b.chunkLen),
                        reinterpret_cast<const char*>(m_base + b.dataOff),
                        b.dataLen,
                    };
                }
            }
            idx = (idx + 1u) & mask;
        }
        return std::nullopt;
    }

    std::optional<ModuleView> lookupModuleOrPath(std::string_view rawSpec) const noexcept {
        if (!m_hdr || rawSpec.empty()) return std::nullopt;
        char buf[512];
        // First try preserving dots inside path if rawSpec ends with .lua or contains '/'
        const bool looksLikeFile = (rawSpec.find('/') != std::string_view::npos ||
                                    rawSpec.find('\\') != std::string_view::npos ||
                                    (rawSpec.size() > 4 && rawSpec.substr(rawSpec.size() - 4) == ".lua"));
        if (looksLikeFile) {
            const size_t n1 = normalizeModuleKeyToBuf(rawSpec, buf, sizeof(buf), false);
            if (auto hit = lookupNormalizedKey(std::string_view(buf, n1))) return hit;
        }
        const size_t n2 = normalizeModuleKeyToBuf(rawSpec, buf, sizeof(buf), true);
        if (auto hit = lookupNormalizedKey(std::string_view(buf, n2))) return hit;

        // Also support ".../init" fallback
        if (n2 + 5 < sizeof(buf)) {
            std::memcpy(buf + n2, "/init", 5);
            if (auto hit = lookupNormalizedKey(std::string_view(buf, n2 + 5))) return hit;
        }
        return std::nullopt;
    }

    std::optional<std::string_view> lookupI18n(std::string_view locale, std::string_view key) const noexcept {
        if (!m_hdr || m_hdr->i18nBucketCount == 0 || locale.empty() || key.empty()) return std::nullopt;
        const uint64_t h = fnv1a64Pair(locale, key);
        const uint32_t mask = m_hdr->i18nBucketCount - 1u;
        uint32_t idx = static_cast<uint32_t>(h) & mask;
        for (uint32_t step = 0; step < m_hdr->i18nBucketCount; ++step) {
            const VfsI18nBucket& b = m_i18nBuckets[idx];
            if (b.hash == 0ull) return std::nullopt;
            if (b.hash == h && b.locLen == locale.size() && b.keyLen == key.size()) {
                if (b.locOff > m_size || b.locLen > m_size - b.locOff ||
                    b.keyOff > m_size || b.keyLen > m_size - b.keyOff ||
                    b.valOff > m_size || b.valLen > m_size - b.valOff) {
                    return std::nullopt;
                }
                const char* lPtr = reinterpret_cast<const char*>(m_base + b.locOff);
                const char* kPtr = reinterpret_cast<const char*>(m_base + b.keyOff);
                if (std::memcmp(lPtr, locale.data(), b.locLen) == 0 &&
                    std::memcmp(kPtr, key.data(), b.keyLen) == 0) {
                    ++m_i18nHits;
                    return std::string_view(reinterpret_cast<const char*>(m_base + b.valOff), b.valLen);
                }
            }
            idx = (idx + 1u) & mask;
        }
        return std::nullopt;
    }

    int loadIntoLua(lua_State* L, const ModuleView& mv) const {
        const std::string safeChunkName(mv.chunkName.data(), mv.chunkName.size());
        return luaL_loadbuffer(L, mv.data, mv.size, safeChunkName.c_str());
    }

private:
    bool validateHeader() noexcept {
        if (!m_base || m_size < sizeof(VfsHeader)) return false;
        const auto* hdr = reinterpret_cast<const VfsHeader*>(m_base);
        if (std::memcmp(hdr->magic, kVfsMagic, 8) != 0 || hdr->version != kVfsVersion) return false;
        if (hdr->totalBytes != m_size) return false;
        if (hdr->modBucketCount == 0 || (hdr->modBucketCount & (hdr->modBucketCount - 1u)) != 0) return false;
        if (hdr->i18nBucketCount > 0 && (hdr->i18nBucketCount & (hdr->i18nBucketCount - 1u)) != 0) return false;
        const uint64_t modBytes = static_cast<uint64_t>(hdr->modBucketCount) * sizeof(VfsModuleBucket);
        if (hdr->modBucketsOffset > m_size || modBytes > m_size - hdr->modBucketsOffset) {
            return false;
        }
        const uint64_t i18nBytes = static_cast<uint64_t>(hdr->i18nBucketCount) * sizeof(VfsI18nBucket);
        if (hdr->i18nBucketsOffset > m_size || i18nBytes > m_size - hdr->i18nBucketsOffset) {
            return false;
        }
        m_hdr         = hdr;
        m_modBuckets  = reinterpret_cast<const VfsModuleBucket*>(m_base + hdr->modBucketsOffset);
        m_i18nBuckets = reinterpret_cast<const VfsI18nBucket*>(m_base + hdr->i18nBucketsOffset);
        return true;
    }

#if defined(_WIN32)
    HANDLE m_winFile = INVALID_HANDLE_VALUE;
    HANDLE m_winMap  = nullptr;
#else
    int m_fd = -1;
#endif
    const uint8_t*         m_base        = nullptr;
    size_t                 m_size        = 0;
    const VfsHeader*       m_hdr         = nullptr;
    const VfsModuleBucket* m_modBuckets  = nullptr;
    const VfsI18nBucket*   m_i18nBuckets = nullptr;
    uint64_t               m_mountOpenSyscalls = 0;
    uint64_t               m_mountStatSyscalls = 0;
    mutable uint64_t       m_moduleHits        = 0;
    mutable uint64_t       m_i18nHits          = 0;
};

} // namespace gclient::vfs
