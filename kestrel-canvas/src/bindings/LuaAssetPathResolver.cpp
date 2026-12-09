#include "bindings/LuaAssetPathResolver.h"
#include "assets/BtDecryptHook.h"
#include <mutex>
#include <unordered_map>
#include <utility>

namespace gclient::bindings {

std::string resolveVietnameseTtfPath(std::string_view rawFn) {
    auto* fu = ax::FileUtils::getInstance();
    if (!fu) return {};
    if (!rawFn.empty()) {
        const std::string s(rawFn);
        if (fu->isFileExist(s)) return s;
        if (const std::string prefixed = "fonts/" + s; fu->isFileExist(prefixed)) return prefixed;
    }
    for (const char* cand : {"UTM-Cafeta.ttf", "fonts/UTM-Cafeta.ttf", "FZY4JW--GB1-0.ttf", "fonts/FZY4JW--GB1-0.ttf"}) {
        if (fu->isFileExist(cand)) return cand;
    }
    return {};
}

namespace {
constexpr size_t kMaxVariantExistCacheEntries = 16384;
std::mutex                            g_variantExistCacheMutex;
uint64_t                              g_variantExistCacheEpoch = 0;
std::unordered_map<std::string, bool> g_variantExistCache;

}

bool doesAnyVariantExist(const std::string& rawPath) {
    if (rawPath.empty()) return false;
    auto* fu = ax::FileUtils::getInstance();
    if (!fu) return false;

    const std::string norm = gclient::assets::NormalizeAssetPath(rawPath);
    if (norm.empty()) return false;

    const bool     cacheable = !fu->isAbsolutePath(norm);
    const uint64_t curEpoch  = cacheable ? gclient::assets::GetAssetLookupEpoch() : 0;
    if (cacheable) {
        std::lock_guard<std::mutex> lock(g_variantExistCacheMutex);
        if (g_variantExistCacheEpoch != curEpoch) {
            g_variantExistCache.clear();
            g_variantExistCacheEpoch = curEpoch;
        } else if (auto it = g_variantExistCache.find(norm); it != g_variantExistCache.end()) {
            return it->second;
        }
    }

    bool found = fu->isFileExist(norm);
    if (!found && gclient::compat::ResolveConvertedAssetPath(norm) != norm) {
        found = true;
    }
    if (!found) {
        static constexpr std::pair<std::string_view, const char*> kBinAlts[] = {
            {".xml", ".xmlb"}, {".json", ".pb"}, {".plist", ".plistb"},
        };
        for (const auto& [srcExt, binExt] : kBinAlts) {
            if (norm.ends_with(srcExt) &&
                fu->isFileExist(gclient::assets::ReplaceFileExtension(norm, binExt))) {
                found = true;
                break;
            }
        }
    }

    if (cacheable) {
        std::lock_guard<std::mutex> lock(g_variantExistCacheMutex);
        if (g_variantExistCacheEpoch == curEpoch) {
            if (g_variantExistCache.size() >= kMaxVariantExistCacheEntries) g_variantExistCache.clear();
            g_variantExistCache[norm] = found;
        }
    }
    return found;
}

std::string tryMatchSpriteFrameKey(const char* rawPath, bool allowBasenameFallback) {
    if (!rawPath || !*rawPath) return {};
    auto* sfc = ax::SpriteFrameCache::getInstance();
    if (!sfc) return {};

    const char* strippedHash = (*rawPath == '#') ? (rawPath + 1) : rawPath;
    if (!*strippedHash) return {};
    if (sfc->getSpriteFrameByName(strippedHash) != nullptr) return std::string(strippedHash);

    const std::string norm = gclient::assets::NormalizeAssetPath(strippedHash);
    if (!norm.empty() && norm != strippedHash && sfc->getSpriteFrameByName(norm) != nullptr) return norm;

    if (norm.starts_with("res/")) {
        const std::string withoutRes = norm.substr(4);
        if (!withoutRes.empty() && sfc->getSpriteFrameByName(withoutRes) != nullptr) return withoutRes;
    }

    if (allowBasenameFallback) {
        const size_t slash = norm.find_last_of('/');
        if (slash != std::string::npos && slash + 1 < norm.size()) {
            const std::string base = norm.substr(slash + 1);
            if (sfc->getSpriteFrameByName(base) != nullptr) return base;
        }
    }
    return {};
}

ax::ui::Widget::TextureResType resolveWidgetTexArg(
    const char* rawPath,
    int explicitTexType,
    bool hasExplicitType,
    std::string& outPath)
{
    if (!rawPath || !*rawPath) {
        outPath.clear();
        return ax::ui::Widget::TextureResType::LOCAL;
    }
    if (hasExplicitType && explicitTexType == 1) {
        if (std::string plistKey = tryMatchSpriteFrameKey(rawPath, true); !plistKey.empty()) {
            outPath = std::move(plistKey);
            return ax::ui::Widget::TextureResType::PLIST;
        }
    }
    if (*rawPath != '#') {
        const std::string resolved = gclient::compat::ResolveConvertedAssetPath(rawPath);
        if (ax::FileUtils::getInstance()->isFileExist(resolved)) {
            outPath = resolved;
            return ax::ui::Widget::TextureResType::LOCAL;
        }
        if (std::string plistKey = tryMatchSpriteFrameKey(rawPath, true); !plistKey.empty()) {
            outPath = std::move(plistKey);
            return ax::ui::Widget::TextureResType::PLIST;
        }
        outPath = resolved;
        return hasExplicitType
            ? static_cast<ax::ui::Widget::TextureResType>(explicitTexType)
            : ax::ui::Widget::TextureResType::LOCAL;
    }

    if (std::string plistKey = tryMatchSpriteFrameKey(rawPath, true); !plistKey.empty()) {
        outPath = std::move(plistKey);
        return ax::ui::Widget::TextureResType::PLIST;
    }
    outPath = rawPath + 1;
    return ax::ui::Widget::TextureResType::PLIST;
}



}
