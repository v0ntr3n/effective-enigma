// ============================================================================
// axmol_headless_fileutils.cpp
// Headless Linux implementation of ax::FileUtils & ax::FileUtilsLinux with
// deterministic stat-syscall counting so real BtDecryptFileUtils (from
// kestrel-canvas/src/assets/BtDecryptHook.cpp) executes natively in Linux PBT.
// ============================================================================

#include <atomic>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <memory>
#include <sys/stat.h>

#include "platform/FileUtils.h"
#include "platform/linux/FileUtils-linux.h"

std::atomic<uint64_t> g_pbtStatSyscallCount{0};

namespace ax {

namespace {
bool g_popupNotifyFlag = false;
} // namespace

void CCLog(const char*, ...) {}
Value::~Value() = default;

FileUtils* FileUtils::s_sharedFileUtils = nullptr;

FileUtils* FileUtils::getInstance() {
    if (!s_sharedFileUtils) {
        auto* p = new FileUtilsLinux();
        p->init();
        s_sharedFileUtils = p;
    }
    return s_sharedFileUtils;
}

void FileUtils::destroyInstance() {
    delete s_sharedFileUtils;
    s_sharedFileUtils = nullptr;
}

void FileUtils::setDelegate(FileUtils* delegate) {
    if (s_sharedFileUtils && s_sharedFileUtils != delegate) {
        delete s_sharedFileUtils;
    }
    s_sharedFileUtils = delegate;
}

FileUtils::FileUtils()  = default;
FileUtils::~FileUtils() = default;

bool FileUtils::init() {
    _searchPathArray.push_back(_defaultResRootPath);
    return true;
}

void FileUtils::purgeCachedEntries() {
    _fullPathCache.clear();
    _fullPathCacheDir.clear();
}

void FileUtils::setPopupNotify(bool notify) { g_popupNotifyFlag = notify; }
bool FileUtils::isPopupNotify() const { return g_popupNotifyFlag; }

const std::vector<std::string>& FileUtils::getSearchPaths() const { return _searchPathArray; }
const std::vector<std::string>& FileUtils::getOriginalSearchPaths() const { return _originalSearchPaths; }

void FileUtils::setDefaultResourceRootPath(std::string_view path) {
    _defaultResRootPath = std::string(path);
    if (!_defaultResRootPath.empty() && _defaultResRootPath.back() != '/') {
        _defaultResRootPath.push_back('/');
    }
}

void FileUtils::setWritablePath(std::string_view writablePath) {
    _writablePath = std::string(writablePath);
    if (!_writablePath.empty() && _writablePath.back() != '/') {
        _writablePath.push_back('/');
    }
}

void FileUtils::setSearchPaths(const std::vector<std::string>& searchPaths) {
    _originalSearchPaths = searchPaths;
    _fullPathCache.clear();
    _fullPathCacheDir.clear();
    _searchPathArray.clear();
    for (const auto& path : _originalSearchPaths) {
        std::string p = path;
        if (!p.empty() && p.back() != '/') p.push_back('/');
        _searchPathArray.push_back(std::move(p));
    }
}

void FileUtils::addSearchPath(std::string_view searchpath, bool front) {
    std::string p(searchpath);
    if (!p.empty() && p.back() != '/') p.push_back('/');
    if (front) {
        _originalSearchPaths.insert(_originalSearchPaths.begin(), std::string(searchpath));
        _searchPathArray.insert(_searchPathArray.begin(), std::move(p));
    } else {
        _originalSearchPaths.emplace_back(searchpath);
        _searchPathArray.push_back(std::move(p));
    }
}

bool FileUtils::isAbsolutePath(std::string_view path) const {
    return !path.empty() && (path[0] == '/' || (path.size() > 2 && path[1] == ':'));
}

std::string FileUtils::getFullPathForFilenameWithinDirectory(std::string_view directory,
                                                             std::string_view filename) const {
    std::string ret(directory);
    if (!ret.empty() && ret.back() != '/') ret.push_back('/');
    ret.append(filename);
    if (!isFileExistInternal(ret)) ret.clear();
    return ret;
}

std::string FileUtils::getPathForFilename(std::string_view filename,
                                          std::string_view searchPath) const {
    std::string file(filename);
    std::string file_path;
    size_t pos = filename.find_last_of('/');
    if (pos != std::string_view::npos) {
        file_path = filename.substr(0, pos + 1);
        file      = filename.substr(pos + 1);
    }
    std::string path(searchPath);
    path.append(file_path);
    return getFullPathForFilenameWithinDirectory(path, file);
}

std::string FileUtils::getPathForDirectory(std::string_view dir, std::string_view searchPath) const {
    std::string cand(searchPath);
    if (!cand.empty() && cand.back() != '/') cand.push_back('/');
    cand.append(dir);
    return isDirectoryExistInternal(cand) ? cand : std::string{};
}

std::string FileUtils::fullPathForFilename(std::string_view filename) const {
    if (filename.empty()) return {};
    if (isAbsolutePath(filename)) return std::string(filename);
    if (auto it = _fullPathCache.find(filename); it != _fullPathCache.end()) {
        return it->second;
    }
    for (const auto& searchIt : _searchPathArray) {
        std::string fullpath = getPathForFilename(filename, searchIt);
        if (!fullpath.empty()) {
            _fullPathCache.emplace(filename, fullpath);
            return fullpath;
        }
    }
    return {};
}

std::string FileUtils::fullPathForDirectory(std::string_view dir) const {
    if (dir.empty()) return {};
    if (isAbsolutePath(dir)) return std::string(dir);
    if (auto it = _fullPathCacheDir.find(dir); it != _fullPathCacheDir.end()) return it->second;
    for (const auto& sp : _searchPathArray) {
        std::string res = getPathForDirectory(dir, sp);
        if (!res.empty()) {
            _fullPathCacheDir.emplace(dir, res);
            return res;
        }
    }
    return {};
}

bool FileUtils::isFileExist(std::string_view filename) const {
    if (filename.empty()) return false;
    if (isAbsolutePath(filename)) return isFileExistInternal(filename);
    return !fullPathForFilename(filename).empty();
}

bool FileUtils::isDirectoryExistInternal(std::string_view dirPath) const {
    std::error_code ec;
    return std::filesystem::is_directory(std::filesystem::path(dirPath), ec);
}

bool FileUtils::isDirectoryExist(std::string_view dirPath) const {
    if (dirPath.empty()) return false;
    if (isAbsolutePath(dirPath)) return isDirectoryExistInternal(dirPath);
    return !fullPathForDirectory(dirPath).empty();
}

FileUtils::Status FileUtils::getContents(std::string_view filename, ResizableBuffer* buffer) const {
    if (filename.empty() || !buffer) return Status::NotInitialized;
    std::string fullPath = fullPathForFilename(filename);
    if (fullPath.empty()) return Status::NotExists;
    std::ifstream ifs(fullPath, std::ios::binary | std::ios::ate);
    if (!ifs) return Status::OpenFailed;
    const auto sz = ifs.tellg();
    if (sz < 0) return Status::ReadFailed;
    buffer->resize(static_cast<size_t>(sz));
    ifs.seekg(0, std::ios::beg);
    if (sz > 0 && !ifs.read(static_cast<char*>(buffer->buffer()), sz)) return Status::ReadFailed;
    return Status::OK;
}

Data FileUtils::getDataFromFile(std::string_view filename) const {
    Data d;
    std::string fullPath = fullPathForFilename(filename);
    if (fullPath.empty()) return d;
    std::ifstream ifs(fullPath, std::ios::binary | std::ios::ate);
    if (!ifs) return d;
    const auto sz = ifs.tellg();
    if (sz <= 0) return d;
    auto* buf = static_cast<unsigned char*>(std::malloc(static_cast<size_t>(sz)));
    ifs.seekg(0, std::ios::beg);
    ifs.read(reinterpret_cast<char*>(buf), sz);
    d.fastSet(buf, static_cast<ssize_t>(sz));
    return d;
}

bool FileUtils::createDirectories(std::string_view dirPath) const {
    std::error_code ec;
    return std::filesystem::create_directories(std::filesystem::path(dirPath), ec) ||
           std::filesystem::is_directory(std::filesystem::path(dirPath), ec);
}
bool FileUtils::writeStringToFile(std::string_view dataStr, std::string_view fullPath) const {
    std::filesystem::path p{std::string(fullPath)};
    std::error_code ec;
    if (p.has_parent_path()) std::filesystem::create_directories(p.parent_path(), ec);
    std::ofstream ofs{p, std::ios::binary | std::ios::trunc};
    if (!ofs) return false;
    ofs.write(dataStr.data(), static_cast<std::streamsize>(dataStr.size()));
    return ofs.good();
}
bool FileUtils::writeDataToFile(const Data& data, std::string_view fullPath) const {
    std::filesystem::path p{std::string(fullPath)};
    std::error_code ec;
    if (p.has_parent_path()) std::filesystem::create_directories(p.parent_path(), ec);
    std::ofstream ofs{p, std::ios::binary | std::ios::trunc};
    if (!ofs) return false;
    if (!data.isNull()) ofs.write(reinterpret_cast<const char*>(data.getBytes()), data.getSize());
    return ofs.good();
}
bool FileUtils::writeToFile(const ValueMap&, std::string_view) const { return false; }
bool FileUtils::writeValueMapToFile(const ValueMap&, std::string_view) const { return false; }
bool FileUtils::writeValueVectorToFile(const ValueVector&, std::string_view) const { return false; }
bool FileUtils::removeFile(std::string_view filepath) const {
    std::error_code ec;
    return std::filesystem::remove(std::filesystem::path(filepath), ec);
}
bool FileUtils::removeDirectory(std::string_view dirPath) const {
    std::error_code ec;
    return std::filesystem::remove_all(std::filesystem::path(dirPath), ec) > 0;
}
bool FileUtils::renameFile(std::string_view path, std::string_view oldname, std::string_view name) const {
    std::string base(path);
    if (!base.empty() && base.back() != '/') base.push_back('/');
    return renameFile(base + std::string(oldname), base + std::string(name));
}
bool FileUtils::renameFile(std::string_view oldfullpath, std::string_view newfullpath) const {
    std::error_code ec;
    std::filesystem::rename(std::filesystem::path(oldfullpath), std::filesystem::path(newfullpath), ec);
    return !ec;
}

std::string FileUtils::getStringFromFile(std::string_view filename) const {
    std::string s;
    getContents(filename, &s);
    return s;
}
void FileUtils::getStringFromFile(std::string_view, std::function<void(std::string)>) const {}
void FileUtils::getDataFromFile(std::string_view, std::function<void(Data)>) const {}
void FileUtils::isFileExist(std::string_view, std::function<void(bool)>) const {}
void FileUtils::isDirectoryExist(std::string_view, std::function<void(bool)>) const {}
void FileUtils::writeStringToFile(std::string, std::string_view, std::function<void(bool)>) const {}
void FileUtils::writeDataToFile(Data, std::string_view, std::function<void(bool)>) const {}
void FileUtils::writeValueMapToFile(ValueMap, std::string_view, std::function<void(bool)>) const {}
void FileUtils::writeValueVectorToFile(ValueVector, std::string_view, std::function<void(bool)>) const {}
void FileUtils::removeFile(std::string_view, std::function<void(bool)>) const {}
void FileUtils::renameFile(std::string_view, std::string_view, std::string_view, std::function<void(bool)>) const {}
std::string FileUtils::fullPathFromRelativeFile(std::string_view filename, std::string_view relativeFile) const {
    auto slash = relativeFile.find_last_of('/');
    if (slash == std::string_view::npos) return std::string(filename);
    return fullPathForFilename(std::string(relativeFile.substr(0, slash + 1)) + std::string(filename));
}
ValueMap FileUtils::getValueMapFromFile(std::string_view) const { return {}; }
ValueMap FileUtils::getValueMapFromData(const char*, int) const { return {}; }
ValueVector FileUtils::getValueVectorFromFile(std::string_view) const { return {}; }
void FileUtils::valueMapCompact(ValueMap&) const {}
void FileUtils::valueVectorCompact(ValueVector&) const {}
int64_t FileUtils::getFileSize(std::string_view filepath) const {
    std::string full = fullPathForFilename(filepath);
    if (full.empty()) return -1;
    std::error_code ec;
    auto sz = std::filesystem::file_size(full, ec);
    return ec ? -1 : static_cast<int64_t>(sz);
}
std::vector<std::string> FileUtils::listFiles(std::string_view) const { return {}; }
void FileUtils::listFilesRecursively(std::string_view, std::vector<std::string>*) const {}
std::unique_ptr<IFileStream> FileUtils::openFileStream(std::string_view, IFileStream::Mode) const { return nullptr; }

FileUtilsLinux::FileUtilsLinux() = default;
bool FileUtilsLinux::init() {
    _defaultResRootPath = "/";
    return FileUtils::init();
}
std::string FileUtilsLinux::getWritablePath() const {
    return !_writablePath.empty() ? _writablePath : "/tmp/";
}
std::string FileUtilsLinux::getNativeWritableAbsolutePath() const { return getWritablePath(); }
bool FileUtilsLinux::isFileExistInternal(std::string_view strPath) const {
    std::string p(strPath);
    struct stat sts{};
    g_pbtStatSyscallCount.fetch_add(1, std::memory_order_relaxed);
    return (::stat(p.c_str(), &sts) == 0) && S_ISREG(sts.st_mode);
}

} // namespace ax

#include "assets/BtDecryptHook.h"
#include "common/KestrelBinaryReader.h"
#include <mutex>
#include <unordered_map>

namespace gclient::compat {
namespace {
constexpr size_t                             kMaxConvertedPathCacheEntries = 16384;
std::mutex                                   g_convertedPathCacheMutex;
uint64_t                                     g_convertedPathCacheEpoch = 0;
std::unordered_map<std::string, std::string> g_convertedPathCache;
} // namespace

std::string ResolveConvertedAssetPath(const std::string& rawPath) {
    if (rawPath.empty()) return {};
    const std::string norm = gclient::assets::NormalizeAssetPath(rawPath);
    if (norm.empty()) return {};

    struct ExtRule { std::string_view suffix; size_t trimLen; const char* replacement; };
    static constexpr ExtRule kRules[] = {
        {".pvr.ccz", 8, ".png"},
        {".pkm",     4, ".png"},
        {".pvr",     4, ".png"},
        {".plistb",  7, ".plist"},
        {".jsonb",   6, ".json"},
    };
    const ExtRule* matchedRule = nullptr;
    for (const auto& r : kRules) {
        if (gclient::common::endsWithAsciiCI(norm, r.suffix)) {
            matchedRule = &r;
            break;
        }
    }
    if (!matchedRule) return norm;

    auto* fu = ax::FileUtils::getInstance();
    if (!fu) return norm;

    const bool     cacheable = !fu->isAbsolutePath(norm);
    const uint64_t curEpoch  = cacheable ? gclient::assets::GetAssetLookupEpoch() : 0;
    if (cacheable) {
        std::lock_guard<std::mutex> lock(g_convertedPathCacheMutex);
        if (g_convertedPathCacheEpoch != curEpoch) {
            g_convertedPathCache.clear();
            g_convertedPathCacheEpoch = curEpoch;
        } else if (auto it = g_convertedPathCache.find(norm); it != g_convertedPathCache.end()) {
            return it->second;
        }
    }

    std::string result = norm;
    if (!fu->isFileExist(norm)) {
        std::string cand = norm.substr(0, norm.size() - matchedRule->trimLen) + matchedRule->replacement;
        if (fu->isFileExist(cand)) {
            result = std::move(cand);
        }
    }

    if (cacheable) {
        std::lock_guard<std::mutex> lock(g_convertedPathCacheMutex);
        if (g_convertedPathCacheEpoch == curEpoch) {
            if (g_convertedPathCache.size() >= kMaxConvertedPathCacheEntries) {
                g_convertedPathCache.clear();
            }
            g_convertedPathCache[norm] = result;
        }
    }
    return result;
}
} // namespace gclient::compat
