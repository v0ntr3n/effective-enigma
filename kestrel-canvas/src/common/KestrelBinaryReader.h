#pragma once
// Header-only C++20 endian-safe binary span readers, ASCII case-insensitive matchers, and FNV-1a hashing.

#include <algorithm>
#include <bit>
#include <cctype>
#include <concepts>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <initializer_list>
#include <span>
#include <string>
#include <string_view>
#include <type_traits>
#include <vector>

namespace gclient::common {

template <std::integral T>
constexpr T byteSwap(T val) noexcept {
    using U = std::make_unsigned_t<T>;
    U u = static_cast<U>(val);
    if constexpr (sizeof(T) == 1) return val;
    if constexpr (sizeof(T) == 2) return static_cast<T>(static_cast<U>((u >> 8) | (u << 8)));
    if constexpr (sizeof(T) == 4) {
        return static_cast<T>(((u & 0x000000FFu) << 24) | ((u & 0x0000FF00u) << 8) |
                              ((u & 0x00FF0000u) >> 8) | ((u & 0xFF000000u) >> 24));
    }
    if constexpr (sizeof(T) == 8) {
        return static_cast<T>(((u & 0x00000000000000FFull) << 56) | ((u & 0x000000000000FF00ull) << 40) |
                              ((u & 0x0000000000FF0000ull) << 24) | ((u & 0x00000000FF000000ull) << 8) |
                              ((u & 0x000000FF00000000ull) >> 8)  | ((u & 0x0000FF0000000000ull) >> 24) |
                              ((u & 0x00FF000000000000ull) >> 40) | ((u & 0xFF00000000000000ull) >> 56));
    }
    return val;
}

template <std::integral T>
inline T readLE(const uint8_t* p) noexcept {
    using U = std::make_unsigned_t<T>;
    U v = 0;
    for (size_t i = 0; i < sizeof(T); ++i) v |= static_cast<U>(p[i]) << (i * 8);
    return static_cast<T>(v);
}

template <std::integral T>
inline T readLE(std::span<const uint8_t> buf, size_t offset = 0) noexcept {
    return (offset + sizeof(T) > buf.size()) ? T{0} : readLE<T>(buf.data() + offset);
}

template <std::integral T>
inline T readBE(const uint8_t* p) noexcept {
    using U = std::make_unsigned_t<T>;
    U v = 0;
    for (size_t i = 0; i < sizeof(T); ++i) v = static_cast<U>((v << 8) | static_cast<U>(p[i]));
    return static_cast<T>(v);
}

template <std::integral T>
inline T readBE(std::span<const uint8_t> buf, size_t offset = 0) noexcept {
    return (offset + sizeof(T) > buf.size()) ? T{0} : readBE<T>(buf.data() + offset);
}

template <std::integral T>
constexpr void writeLE(uint8_t* p, T val) noexcept {
    using U = std::make_unsigned_t<T>;
    U u = static_cast<U>(val);
    for (size_t i = 0; i < sizeof(T); ++i) p[i] = static_cast<uint8_t>((u >> (i * 8)) & 0xFFu);
}

template <std::integral T>
constexpr void writeBE(uint8_t* p, T val) noexcept {
    using U = std::make_unsigned_t<T>;
    U u = static_cast<U>(val);
    for (size_t i = 0; i < sizeof(T); ++i) p[sizeof(T) - 1 - i] = static_cast<uint8_t>((u >> (i * 8)) & 0xFFu);
}

constexpr unsigned char asciiLower(unsigned char c) noexcept {
    return (c >= 'A' && c <= 'Z') ? static_cast<unsigned char>(c + ('a' - 'A')) : c;
}

constexpr bool equalsAsciiCI(std::string_view a, std::string_view b) noexcept {
    if (a.size() != b.size()) return false;
    for (size_t i = 0; i < a.size(); ++i) {
        if (asciiLower(static_cast<unsigned char>(a[i])) != asciiLower(static_cast<unsigned char>(b[i]))) return false;
    }
    return true;
}

constexpr bool startsWithAsciiCI(std::string_view s, std::string_view prefix) noexcept {
    return s.size() >= prefix.size() && equalsAsciiCI(s.substr(0, prefix.size()), prefix);
}

constexpr bool endsWithAsciiCI(std::string_view s, std::string_view suffix) noexcept {
    return s.size() >= suffix.size() && equalsAsciiCI(s.substr(s.size() - suffix.size()), suffix);
}

inline std::string toLowerAscii(std::string_view s) {
    std::string out(s);
    for (char& ch : out) ch = static_cast<char>(asciiLower(static_cast<unsigned char>(ch)));
    return out;
}

constexpr std::string_view trimAscii(std::string_view s) noexcept {
    size_t b = 0, e = s.size();
    while (b < e && (s[b] == ' ' || s[b] == '\t' || s[b] == '\r' || s[b] == '\n')) ++b;
    while (e > b && (s[e - 1] == ' ' || s[e - 1] == '\t' || s[e - 1] == '\r' || s[e - 1] == '\n')) --e;
    return s.substr(b, e - b);
}

inline std::string trimCopy(std::string_view s) { return std::string(trimAscii(s)); }

inline bool parseBoundedInt(std::string_view text, int minVal, int maxVal, int& outValue) {
    if (text.empty()) return false;
    std::string tmp(text);
    char* endPtr = nullptr;
    const long parsed = std::strtol(tmp.c_str(), &endPtr, 10);
    if (endPtr == tmp.c_str() || *endPtr != '\0' || parsed < minVal || parsed > maxVal) return false;
    outValue = static_cast<int>(parsed);
    return true;
}

constexpr std::string_view stripUtf8Bom(std::string_view sv) noexcept {
    return (sv.size() >= 3u && static_cast<unsigned char>(sv[0]) == 0xEFu &&
            static_cast<unsigned char>(sv[1]) == 0xBBu && static_cast<unsigned char>(sv[2]) == 0xBFu)
               ? sv.substr(3u)
               : sv;
}

inline std::string toForwardSlash(std::string_view sv) {
    std::string out(sv);
    std::replace(out.begin(), out.end(), '\\', '/');
    return out;
}

constexpr std::string_view stripTrailingSlashes(std::string_view sv, bool keepRootSlash = false) noexcept {
    const size_t minLen = (keepRootSlash && !sv.empty() && (sv[0] == '/' || sv[0] == '\\')) ? 1u : 0u;
    while (sv.size() > minLen && (sv.back() == '/' || sv.back() == '\\')) {
        if (keepRootSlash && sv.size() == 3u && sv[1] == ':') break;
        sv.remove_suffix(1);
    }
    return sv;
}

inline std::string normalizePosixDirPath(std::string_view sv) {
    std::string p = toForwardSlash(sv);
    return std::string(stripTrailingSlashes(p, true));
}

inline bool containsAnySubstring(std::string_view hay, std::initializer_list<std::string_view> needles) noexcept {
    for (std::string_view n : needles) {
        if (!n.empty() && hay.find(n) != std::string_view::npos) return true;
    }
    return false;
}

inline void appendUniqueString(std::vector<std::string>& out, const std::string& candidate) {
    if (!candidate.empty() && std::find(out.begin(), out.end(), candidate) == out.end()) {
        out.push_back(candidate);
    }
}

inline std::string readFixedCString(std::span<const uint8_t> buf, size_t offset, size_t maxLen) {
    if (offset >= buf.size()) return {};
    const size_t avail = std::min(maxLen, buf.size() - offset);
    size_t len = 0;
    while (len < avail && buf[offset + len] != 0) ++len;
    return std::string(reinterpret_cast<const char*>(buf.data() + offset), len);
}

inline bool readValidatedFixedCString(const uint8_t* ptr, size_t maxLen, bool requireNonEmpty, std::string* outStr = nullptr) {
    const void* nulPos = ptr ? std::memchr(ptr, '\0', maxLen) : nullptr;
    if (!nulPos) return false;
    const size_t len = static_cast<size_t>(static_cast<const uint8_t*>(nulPos) - ptr);
    if (requireNonEmpty && len == 0) return false;
    for (size_t i = 0; i < len; ++i) {
        if (ptr[i] < 0x20u || ptr[i] == 0x7Fu) return false;
    }
    if (outStr) outStr->assign(reinterpret_cast<const char*>(ptr), len);
    return true;
}

inline bool looksLikePlaintextXml(const uint8_t* data, size_t size, bool includeArmatureTags = false) noexcept {
    if (!data || size == 0) return false;
    const std::string_view sv = trimAscii(stripUtf8Bom(std::string_view(reinterpret_cast<const char*>(data), size)));
    if (startsWithAsciiCI(sv, "<?xml") || startsWithAsciiCI(sv, "<plist") ||
        startsWithAsciiCI(sv, "<!doctype") || startsWithAsciiCI(sv, "<!--")) {
        return true;
    }
    return includeArmatureTags && (startsWithAsciiCI(sv, "<skeleton") || startsWithAsciiCI(sv, "<armature"));
}

constexpr uint64_t fnv1a64(std::string_view s) noexcept {
    uint64_t h = 14695981039346656037ull;
    for (unsigned char c : s) {
        h ^= static_cast<uint64_t>(c);
        h *= 1099511628211ull;
    }
    return h;
}

} // namespace gclient::common
