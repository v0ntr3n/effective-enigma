#pragma once
// ============================================================================
// KestrelDbMmapReader.h
// Zero-GC Memory-Mapped Indexed Static DB Snapshot Reader (`KDBX100`) (#13).
// Maps flat binary DB snapshot into virtual address space outside LuaJIT GC64 heap,
// supporting O(1) FNV-1a table lookup and zero-copy std::string_view section slices.
// ============================================================================

#include <cstdint>
#include <cstring>
#include <string>
#include <string_view>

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

namespace gclient::assets {

inline constexpr char kDbMmapMagic[8] = {'K', 'D', 'B', 'X', '1', '0', '0', '\0'};
inline constexpr uint32_t kDbMmapVersion = 1u;

#pragma pack(push, 1)
struct KdbxHeader {
    char magic[8];
    uint32_t version;
    uint32_t bucketCount; // power of 2
    uint32_t entryCount;
    uint32_t reserved;
    uint64_t bucketsOffset;
    uint64_t blobOffset;
    uint64_t totalBytes;
};

struct KdbxBucket {
    uint64_t hash; // 0 == empty slot; FNV-1a 64-bit
    uint32_t nameOff;
    uint32_t nameLen;
    uint64_t dataOff;
    uint64_t dataLen;
};
#pragma pack(pop)

static_assert(sizeof(KdbxHeader) == 48, "KdbxHeader must be 48 bytes");
static_assert(sizeof(KdbxBucket) == 32, "KdbxBucket must be 32 bytes");

inline constexpr uint64_t kdbxFnv1a64(std::string_view sv) noexcept {
    uint64_t h = 14695981039346656037ull;
    for (unsigned char c : sv) {
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    return (h == 0ull) ? 1ull : h;
}

class KestrelDbMmapReader {
public:
    KestrelDbMmapReader() = default;
    ~KestrelDbMmapReader() { close(); }

    KestrelDbMmapReader(const KestrelDbMmapReader&) = delete;
    KestrelDbMmapReader& operator=(const KestrelDbMmapReader&) = delete;

    bool open(const std::string& path) {
        close();
#if defined(_WIN32)
        int wlen = MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, nullptr, 0);
        if (wlen <= 1) return false;
        std::wstring wpath(static_cast<size_t>(wlen - 1), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, wpath.data(), wlen);
        HANDLE hFile = CreateFileW(wpath.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr,
                                   OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL | FILE_FLAG_RANDOM_ACCESS, nullptr);
        if (hFile == INVALID_HANDLE_VALUE) return false;
        LARGE_INTEGER sz{};
        if (!GetFileSizeEx(hFile, &sz) || sz.QuadPart < static_cast<LONGLONG>(sizeof(KdbxHeader))) {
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
        fileHandle_ = hFile;
        mapHandle_ = hMap;
        base_ = static_cast<const uint8_t*>(view);
        size_ = static_cast<size_t>(sz.QuadPart);
#else
        int fd = ::open(path.c_str(), O_RDONLY);
        if (fd < 0) return false;
        struct stat st{};
        if (::fstat(fd, &st) != 0 || st.st_size < static_cast<off_t>(sizeof(KdbxHeader))) {
            ::close(fd);
            return false;
        }
        void* view = ::mmap(nullptr, static_cast<size_t>(st.st_size), PROT_READ, MAP_PRIVATE, fd, 0);
        ::close(fd);
        if (view == MAP_FAILED) return false;
        base_ = static_cast<const uint8_t*>(view);
        size_ = static_cast<size_t>(st.st_size);
#endif
        if (!validateHeader()) {
            close();
            return false;
        }
        return true;
    }

    void close() noexcept {
#if defined(_WIN32)
        if (base_) {
            UnmapViewOfFile(base_);
            base_ = nullptr;
        }
        if (mapHandle_) {
            CloseHandle(mapHandle_);
            mapHandle_ = nullptr;
        }
        if (fileHandle_ != INVALID_HANDLE_VALUE) {
            CloseHandle(fileHandle_);
            fileHandle_ = INVALID_HANDLE_VALUE;
        }
#else
        if (base_ && size_ > 0) {
            ::munmap(const_cast<uint8_t*>(base_), size_);
            base_ = nullptr;
        }
#endif
        size_ = 0;
        header_ = nullptr;
        buckets_ = nullptr;
    }

    bool isOpen() const noexcept { return base_ != nullptr && header_ != nullptr; }
    uint32_t entryCount() const noexcept { return header_ ? header_->entryCount : 0u; }

    std::string_view lookupTable(std::string_view tableName) const noexcept {
        if (!isOpen() || tableName.empty() || header_->bucketCount == 0u) return {};
        const uint64_t h = kdbxFnv1a64(tableName);
        const uint32_t mask = header_->bucketCount - 1u;
        uint32_t idx = static_cast<uint32_t>(h) & mask;
        for (uint32_t probe = 0; probe < header_->bucketCount; ++probe) {
            const KdbxBucket& b = buckets_[idx];
            if (b.hash == 0ull) return {};
            if (b.hash == h && b.nameLen == tableName.size()) {
                const uint64_t nEnd = static_cast<uint64_t>(b.nameOff) + b.nameLen;
                if (nEnd <= size_ &&
                    std::memcmp(base_ + b.nameOff, tableName.data(), tableName.size()) == 0) {
                    if (b.dataOff <= size_ && b.dataLen <= size_ - b.dataOff) {
                        return std::string_view(reinterpret_cast<const char*>(base_ + b.dataOff),
                                                static_cast<size_t>(b.dataLen));
                    }
                    return {};
                }
            }
            idx = (idx + 1u) & mask;
        }
        return {};
    }

private:
    bool validateHeader() noexcept {
        if (!base_ || size_ < sizeof(KdbxHeader)) return false;
        const auto* hdr = reinterpret_cast<const KdbxHeader*>(base_);
        if (std::memcmp(hdr->magic, kDbMmapMagic, sizeof(kDbMmapMagic)) != 0) return false;
        if (hdr->version != kDbMmapVersion) return false;
        if (hdr->bucketCount == 0u || (hdr->bucketCount & (hdr->bucketCount - 1u)) != 0u) return false;
        if (hdr->totalBytes > size_) return false;
        const uint64_t tableBytes = static_cast<uint64_t>(hdr->bucketCount) * sizeof(KdbxBucket);
        if (hdr->bucketsOffset > size_ || tableBytes > size_ - hdr->bucketsOffset) return false;
        header_ = hdr;
        buckets_ = reinterpret_cast<const KdbxBucket*>(base_ + hdr->bucketsOffset);
        return true;
    }

    const uint8_t* base_ = nullptr;
    size_t size_ = 0;
    const KdbxHeader* header_ = nullptr;
    const KdbxBucket* buckets_ = nullptr;
#if defined(_WIN32)
    HANDLE fileHandle_ = INVALID_HANDLE_VALUE;
    HANDLE mapHandle_ = nullptr;
#endif
};

} // namespace gclient::assets
