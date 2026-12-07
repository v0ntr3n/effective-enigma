#pragma once
// Header-only C++20 Win32/POSIX UTF-8 <-> UTF-16 path conversion, environment/file I/O readers, and URL codecs.

#include "common/KestrelBinaryReader.h"
#include "common/KestrelCrypto.h"

#include <cstdlib>
#include <cwchar>
#include <filesystem>
#include <fstream>
#include <initializer_list>
#include <iterator>
#include <map>
#include <string>
#include <string_view>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
extern "C" char** environ;
#endif

namespace gclient::utf8 {

constexpr bool hasBootstrapEnvPrefix(std::string_view key) noexcept {
    return key.starts_with("KESTREL_") || key.starts_with("COBALT_") || key.starts_with("GCLIENT_");
}

#ifdef _WIN32
inline std::wstring utf8ToWide(std::string_view utf8) {
    if (utf8.empty()) return {};
    DWORD flags = MB_ERR_INVALID_CHARS;
    int req = ::MultiByteToWideChar(CP_UTF8, flags, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
    if (req <= 0) {
        flags = 0;
        req = ::MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
    }
    if (req <= 0) return {};
    std::wstring wide(static_cast<size_t>(req), L'\0');
    ::MultiByteToWideChar(CP_UTF8, flags, utf8.data(), static_cast<int>(utf8.size()), wide.data(), req);
    return wide;
}

inline std::string wideToUtf8(std::wstring_view wide) {
    if (wide.empty()) return {};
    const int req = ::WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), nullptr, 0, nullptr, nullptr);
    if (req <= 0) return {};
    std::string utf8(static_cast<size_t>(req), '\0');
    ::WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), utf8.data(), req, nullptr, nullptr);
    return utf8;
}

inline std::filesystem::path utf8ToFsPath(std::string_view utf8) { return std::filesystem::path(utf8ToWide(utf8)); }
inline std::string fsPathToUtf8(const std::filesystem::path& p) { return wideToUtf8(p.wstring()); }

inline std::string readEnvUtf8(const char* name) {
    if (!name || !*name) return {};
    const std::wstring wName = utf8ToWide(name);
    const DWORD needed = ::GetEnvironmentVariableW(wName.c_str(), nullptr, 0);
    if (needed == 0) return {};
    std::wstring buf(static_cast<size_t>(needed), L'\0');
    const DWORD written = ::GetEnvironmentVariableW(wName.c_str(), buf.data(), needed);
    if (written == 0 || written >= needed) return {};
    buf.resize(static_cast<size_t>(written));
    return gclient::common::trimCopy(wideToUtf8(buf));
}

inline void writeEnvUtf8(const char* name, std::string_view value) {
    if (!name || !*name) return;
    const std::wstring wName = utf8ToWide(name);
    const std::wstring wVal  = utf8ToWide(value);
    if (!wName.empty()) ::SetEnvironmentVariableW(wName.c_str(), wVal.c_str());
}

inline void collectBootstrapEnvMap(std::map<std::string, std::string>& outMap, bool overwriteExisting = true) {
    LPWCH block = ::GetEnvironmentStringsW();
    if (!block) return;
    for (LPCWSTR cur = block; *cur != L'\0'; cur += std::wcslen(cur) + 1) {
        if (*cur == L'=') continue;
        const std::string entry = wideToUtf8(cur);
        const std::size_t eq = entry.find('=');
        if (eq == std::string::npos || eq == 0) continue;
        const std::string key = entry.substr(0, eq);
        if (hasBootstrapEnvPrefix(key) && (overwriteExisting || outMap.find(key) == outMap.end())) {
            outMap[key] = entry.substr(eq + 1);
        }
    }
    ::FreeEnvironmentStringsW(block);
}
#else
inline std::filesystem::path utf8ToFsPath(std::string_view utf8) { return std::filesystem::path(utf8); }
inline std::string fsPathToUtf8(const std::filesystem::path& p) { return p.string(); }

inline std::string readEnvUtf8(const char* name) {
    if (!name || !*name) return {};
    const char* v = std::getenv(name);
    return v ? gclient::common::trimCopy(v) : std::string{};
}

inline void writeEnvUtf8(const char* name, std::string_view value) {
    if (name && *name) ::setenv(name, std::string(value).c_str(), 1);
}

inline void collectBootstrapEnvMap(std::map<std::string, std::string>& outMap, bool overwriteExisting = true) {
    if (!environ) return;
    for (char** cur = environ; *cur != nullptr; ++cur) {
        const std::string_view entry(*cur);
        const std::size_t eq = entry.find('=');
        if (eq == std::string_view::npos || eq == 0) continue;
        const std::string key(entry.substr(0, eq));
        if (hasBootstrapEnvPrefix(key) && (overwriteExisting || outMap.find(key) == outMap.end())) {
            outMap[key] = std::string(entry.substr(eq + 1));
        }
    }
}
#endif

inline bool readFileBytes(const std::filesystem::path& p, std::string& out) {
    std::ifstream ifs(p, std::ios::binary);
    if (!ifs.is_open()) return false;
    out.assign((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
    return !ifs.bad();
}

inline bool writeFileBytes(const std::filesystem::path& p, std::string_view content) {
    std::error_code ec;
    if (const auto parent = p.parent_path(); !parent.empty()) {
        std::filesystem::create_directories(parent, ec);
    }
    std::ofstream ofs(p, std::ios::binary | std::ios::trunc);
    if (!ofs.is_open()) return false;
    ofs.write(content.data(), static_cast<std::streamsize>(content.size()));
    ofs.flush();
    return ofs.good();
}

inline std::string firstNonEmptyEnv(std::initializer_list<const char*> names) {
    for (const char* n : names) {
        if (std::string v = readEnvUtf8(n); !v.empty()) return v;
    }
    return {};
}

constexpr bool tryParseEnvBool(std::string_view raw, bool& outVal) noexcept {
    const auto s = gclient::common::trimAscii(raw);
    if (s.empty()) return false;
    if (s == "1" || gclient::common::equalsAsciiCI(s, "true") ||
        gclient::common::equalsAsciiCI(s, "yes") || gclient::common::equalsAsciiCI(s, "on")) {
        outVal = true;
        return true;
    }
    if (s == "0" || gclient::common::equalsAsciiCI(s, "false") ||
        gclient::common::equalsAsciiCI(s, "no") || gclient::common::equalsAsciiCI(s, "off")) {
        outVal = false;
        return true;
    }
    return false;
}

constexpr bool parseEnvBool(std::string_view raw, bool defaultVal = false) noexcept {
    bool v = defaultVal;
    return tryParseEnvBool(raw, v) ? v : defaultVal;
}

inline bool readEnvBool(std::initializer_list<const char*> names, bool defaultVal = false) {
    const std::string raw = firstNonEmptyEnv(names);
    return raw.empty() ? defaultVal : parseEnvBool(raw, defaultVal);
}

inline std::string urlEncode(std::string_view input) {
    static constexpr char kHex[] = "0123456789ABCDEF";
    std::string out;
    out.reserve(input.size() + 16);
    for (unsigned char c : input) {
        if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
            (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.' || c == '~') {
            out.push_back(static_cast<char>(c));
        } else {
            out.push_back('%');
            out.push_back(kHex[(c >> 4) & 0x0Fu]);
            out.push_back(kHex[c & 0x0Fu]);
        }
    }
    return out;
}

inline std::string urlDecode(std::string_view input) {
    std::string out;
    out.reserve(input.size());
    for (size_t i = 0; i < input.size(); ++i) {
        if (input[i] == '+') {
            out.push_back(' ');
        } else if (input[i] == '%' && i + 2 < input.size()) {
            const int hi = gclient::crypto::hexNibble(static_cast<unsigned char>(input[i + 1]));
            const int lo = gclient::crypto::hexNibble(static_cast<unsigned char>(input[i + 2]));
            if (hi >= 0 && lo >= 0) {
                out.push_back(static_cast<char>((hi << 4) | lo));
                i += 2;
            } else {
                out.push_back(input[i]);
            }
        } else {
            out.push_back(input[i]);
        }
    }
    return out;
}

} // namespace gclient::utf8
