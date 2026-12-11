#include "PbGuiLoader.h"

#include "BtDecryptHook.h"
#include "PlistbLoader.h"
#include "XmlbArmatureLoader.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelCrypto.h"
#include "common/KestrelUtf8.h"
#include "CSGUI.pb.h"
#include "CSScene.pb.h"

#include <algorithm>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#include "cocos-ext.h"
#endif

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "diagnostics/CrashAndTelemetry.h"
#include "diagnostics/UiDevToolsServer.h"
#endif

#include "PbGuiLoaderInternal.h"

namespace gclient::assets {

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
namespace pb_detail {

using gclient::common::appendUniqueString;
using gclient::common::containsAnySubstring;
using gclient::common::endsWithAsciiCI;
using gclient::common::looksLikePlaintextXml;
using gclient::common::readLE;
using gclient::common::stripUtf8Bom;
using gclient::common::toLowerAscii;
using gclient::common::trimAscii;

GuiWidgetKind ClassifyWidgetClass(std::string_view cls) noexcept {
    if (cls == "Button" || cls == "TextButton") return GuiWidgetKind::Button;
    if (cls == "CheckBox") return GuiWidgetKind::CheckBox;
    if (cls == "ImageView") return GuiWidgetKind::ImageView;
    if (cls == "Label" || cls == "TextArea" || cls == "Text") return GuiWidgetKind::Label;
    if (cls == "LabelAtlas" || cls == "TextAtlas") return GuiWidgetKind::LabelAtlas;
    if (cls == "LabelBMFont" || cls == "TextBMFont") return GuiWidgetKind::LabelBMFont;
    if (cls == "LoadingBar") return GuiWidgetKind::LoadingBar;
    if (cls == "Slider") return GuiWidgetKind::Slider;
    if (cls == "TextField") return GuiWidgetKind::TextField;
    if (cls == "Panel" || cls == "Layout") return GuiWidgetKind::Layout;
    if (cls == "ScrollView" || cls == "DragPanel") return GuiWidgetKind::ScrollView;
    if (cls == "ListView") return GuiWidgetKind::ListView;
    if (cls == "PageView") return GuiWidgetKind::PageView;
    return GuiWidgetKind::GenericWidget;
}

void LogGuiWarnFmt(const char* fmt, ...) {
    char    msg[320];
    va_list args;
    va_start(args, fmt);
    std::vsnprintf(msg, sizeof(msg), fmt, args);
    va_end(args);
#if !defined(GCLIENT_STANDALONE_BUILD)
    gclient::diagnostics::CrashAndTelemetry::log(gclient::diagnostics::LogLevel::Warn, "PbGuiLoader", "%s", msg);
#endif
    cocos2d::CCLog("[PbGuiLoader][WARN] %s", msg);
}

std::string ExtractDirectoryPrefix(const std::string& normalizedPath) {
    const size_t slashPos = normalizedPath.find_last_of('/');
    return (slashPos == std::string::npos) ? std::string() : normalizedPath.substr(0, slashPos + 1);
}

std::string JoinBaseAndRelativePath(const std::string& baseDir, const std::string& relPath) {
    const std::string normRel = NormalizeAssetPath(relPath);
    if (normRel.empty()) return {};
    if (normRel[0] == '/' || (normRel.size() >= 2 && normRel[1] == ':')) return normRel;

    const std::string normBase = NormalizeAssetPath(baseDir);
    if (normBase.empty() || normBase == ".") return normRel;
    return NormalizeAssetPath(normBase.back() == '/' ? (normBase + normRel) : (normBase + "/" + normRel));
}

std::vector<std::string> BuildRelativeCandidatePaths(const std::string& rawRelPath, const std::string& baseDir) {
    return BuildPbLocalAssetCandidatePaths(rawRelPath, baseDir);
}

bool DoesExactAssetFileExist(const std::string& candidatePath, std::string* outFullPath) {
    if (candidatePath.empty()) return false;
    auto* fu = ax::FileUtils::getInstance();
    if (!fu) return false;
    const std::string full = fu->fullPathForFilename(candidatePath.c_str());
    if (!full.empty() && fu->isFileExist(full)) {
        if (outFullPath) *outFullPath = full;
        return true;
    }
    return false;
}

bool IsNonTextureExtension(std::string_view p) noexcept {
    return endsWithAsciiCI(p, ".fnt") || endsWithAsciiCI(p, ".pb") ||
           endsWithAsciiCI(p, ".xmlb") || endsWithAsciiCI(p, ".tmx");
}

bool DoesAssetOrTextureVariantExist(const std::string& candidatePath) {
    if (DoesExactAssetFileExist(candidatePath)) return true;
    if (endsWithAsciiCI(candidatePath, ".plist")) return DoesExactAssetFileExist(candidatePath + "b");
    if (IsNonTextureExtension(candidatePath)) return false;
    for (const std::string& texCand : PlistbLoader::BuildTextureCandidatePaths(candidatePath)) {
        if (DoesExactAssetFileExist(texCand)) return true;
    }
    return false;
}

std::string ResolveLocalAssetPath(const std::string& rawRelPath, const std::string& baseDir) {
    const std::vector<std::string> candidates = BuildRelativeCandidatePaths(rawRelPath, baseDir);
    if (candidates.empty()) return {};

    auto tryResolveCandidate = [](const std::string& cand, std::string& outResolved) -> bool {
        if (DoesExactAssetFileExist(cand)) {
            outResolved = cand;
            return true;
        }
        if (endsWithAsciiCI(cand, ".plist") && DoesExactAssetFileExist(cand + "b")) {
            outResolved = cand;
            return true;
        }
        if (!IsNonTextureExtension(cand)) {
            for (const std::string& texCand : PlistbLoader::BuildTextureCandidatePaths(cand)) {
                if (DoesExactAssetFileExist(texCand)) {
                    outResolved = texCand;
                    return true;
                }
            }
        }
        return false;
    };

    std::string resolved;
    for (const std::string& cand : candidates) {
        if (tryResolveCandidate(cand, resolved)) return resolved;
    }
    if (!IsNonTextureExtension(candidates.front())) {
        for (const std::string& fbCand : BuildPbFallbackTextureCandidatePaths(rawRelPath)) {
            if (tryResolveCandidate(fbCand, resolved)) return resolved;
        }
    }
    return candidates.front();
}

void TriggerLayoutPass(ax::ui::Layout* layout) {
    if (!layout) return;
    layout->requestDoLayout();
    layout->forceDoLayout();
}

struct TextureCacheAccessor : public ax::TextureCache {
    static void AliasTextureKey(ax::TextureCache* cache, const std::string& key, ax::Texture2D* tex) {
        if (!cache || key.empty() || !tex) return;
        auto& mapRef = cache->*(&TextureCacheAccessor::_textures);
        if (mapRef.find(key) == mapRef.end()) {
            tex->retain();
            mapRef.emplace(key, tex);
        }
    }
};

cocos2d::CCTexture2D* ProbeAndLoadTextureAcrossRoots(const std::string& rawTexPath,
                                                     const std::string& baseDir,
                                                     std::string* outResolvedCand) {
    auto* texCache = ax::Director::getInstance()->getTextureCache();
    auto* fu       = ax::FileUtils::getInstance();
    if (!texCache) return nullptr;

    std::vector<std::string> allCandidates;
    for (const std::string& b : BuildRelativeCandidatePaths(rawTexPath, baseDir)) {
        for (const std::string& tc : PlistbLoader::BuildTextureCandidatePaths(b)) {
            appendUniqueString(allCandidates, tc);
        }
    }

    if (fu) {
        auto tryLoadExisting = [&](const std::vector<std::string>& candList) -> cocos2d::CCTexture2D* {
            for (const std::string& cand : candList) {
                const std::string full = fu->fullPathForFilename(cand.c_str());
                if (!full.empty() && fu->isFileExist(full)) {
                    if (cocos2d::CCTexture2D* tex = gclient::compat::AddImageWithOpaqueJpgRgb565(texCache, full)) {
                        if (outResolvedCand) *outResolvedCand = cand;
                        return tex;
                    }
                }
            }
            return nullptr;
        };
        if (cocos2d::CCTexture2D* tex = tryLoadExisting(allCandidates)) return tex;

        std::vector<std::string> fallbackCandidates;
        for (const std::string& fb : BuildPbFallbackTextureCandidatePaths(rawTexPath)) {
            for (const std::string& tc : PlistbLoader::BuildTextureCandidatePaths(fb)) {
                appendUniqueString(fallbackCandidates, tc);
            }
        }
        if (cocos2d::CCTexture2D* tex = tryLoadExisting(fallbackCandidates)) return tex;
    }
    for (const std::string& cand : allCandidates) {
        if (cocos2d::CCTexture2D* tex = gclient::compat::AddImageWithOpaqueJpgRgb565(texCache, cand)) {
            if (outResolvedCand) *outResolvedCand = cand;
            return tex;
        }
    }
    return nullptr;
}

bool BufferLooksLikeXmlPlistDict(const uint8_t* data, size_t size) {
    if (!data || size < 16 || IsBtEncryptedBuffer(data, size) || !looksLikePlaintextXml(data, size, false)) {
        return false;
    }
    const std::string_view sv = trimAscii(stripUtf8Bom(std::string_view(reinterpret_cast<const char*>(data), size)));
    return sv.find("<plist") != std::string_view::npos && sv.find("<dict") != std::string_view::npos;
}

std::string ExtractXmlKeyStringValue(const std::string& xml, const char* keyName) {
    const std::string needle = std::string("<key>") + keyName + "</key>";
    const size_t      kPos   = xml.find(needle);
    if (kPos == std::string::npos) return {};
    const size_t afterKey = kPos + needle.size();
    const size_t nextKey  = xml.find("<key>", afterKey);
    const size_t emptyTag = xml.find("<string/>", afterKey);
    const size_t sOpen    = xml.find("<string>", afterKey);
    if (emptyTag != std::string::npos && (sOpen == std::string::npos || emptyTag < sOpen) &&
        (nextKey == std::string::npos || emptyTag < nextKey)) {
        return {};
    }
    if (sOpen == std::string::npos || (nextKey != std::string::npos && sOpen > nextKey)) return {};
    const size_t valStart = sOpen + 8;
    const size_t sClose   = xml.find("</string>", valStart);
    return (sClose == std::string::npos) ? std::string() : xml.substr(valStart, sClose - valStart);
}

bool VerifyValidXmlPlistOnDisk(const std::string& xmlCandidate, std::string* outXmlContent) {
    if (xmlCandidate.empty() || endsWithAsciiCI(xmlCandidate, ".plistb") || !DoesExactAssetFileExist(xmlCandidate)) {
        return false;
    }
    unsigned long  sz  = 0;
    unsigned char* buf = LoadAndDecryptFileData(xmlCandidate, &sz, nullptr);
    const bool ok = (buf && sz > 0) && BufferLooksLikeXmlPlistDict(buf, static_cast<size_t>(sz));
    if (ok && outXmlContent) outXmlContent->assign(reinterpret_cast<const char*>(buf), static_cast<size_t>(sz));
    delete[] buf;
    return ok;
}

std::vector<std::string> ExtractFntPageFiles(const uint8_t* data, size_t size) {
    std::vector<std::string> pages;
    if (!data || size < 4) return pages;

    if (data[0] == 'B' && data[1] == 'M' && data[2] == 'F' && data[3] == 3) {
        size_t off = 4;
        while (size - off >= 5u) {
            const uint8_t  blockType = data[off];
            const uint32_t blockSize = readLE<uint32_t>(data + off + 1);
            off += 5u;
            if (static_cast<size_t>(blockSize) > size - off) break;
            if (blockType == 3 && blockSize > 0) {
                size_t pOff = 0;
                while (pOff < static_cast<size_t>(blockSize)) {
                    const uint8_t* start  = data + off + pOff;
                    const size_t   rem    = static_cast<size_t>(blockSize) - pOff;
                    const void*    nulPtr = std::memchr(start, '\0', rem);
                    const size_t   sLen   = nulPtr ? static_cast<size_t>(static_cast<const uint8_t*>(nulPtr) - start) : rem;
                    if (sLen > 0) appendUniqueString(pages, std::string(reinterpret_cast<const char*>(start), sLen));
                    if (!nulPtr) break;
                    pOff += sLen + 1u;
                }
            }
            off += static_cast<size_t>(blockSize);
        }
        return pages;
    }

    const std::string_view content(reinterpret_cast<const char*>(data), size);
    size_t lineStart = 0;
    while (lineStart < content.size()) {
        size_t lineEnd = content.find('\n', lineStart);
        if (lineEnd == std::string_view::npos) lineEnd = content.size();
        const std::string_view line = content.substr(lineStart, lineEnd - lineStart);
        lineStart = lineEnd + 1;

        const size_t pagePos = line.find("page");
        if (pagePos == std::string_view::npos) continue;
        const size_t fileKeyPos = line.find("file=", pagePos);
        if (fileKeyPos == std::string_view::npos) continue;

        size_t valPos = fileKeyPos + 5;
        while (valPos < line.size() && (line[valPos] == ' ' || line[valPos] == '\t')) ++valPos;
        if (valPos >= line.size()) continue;

        if (line[valPos] == '"' || line[valPos] == '\'') {
            const char   quote  = line[valPos++];
            const size_t endPos = line.find(quote, valPos);
            if (endPos != std::string_view::npos && endPos > valPos) {
                appendUniqueString(pages, std::string(line.substr(valPos, endPos - valPos)));
            }
        } else {
            size_t endPos = valPos;
            while (endPos < line.size() && line[endPos] != ' ' && line[endPos] != '\t' &&
                   line[endPos] != '\r' && line[endPos] != '\n' && line[endPos] != '>') {
                ++endPos;
            }
            if (endPos > valPos) appendUniqueString(pages, std::string(line.substr(valPos, endPos - valPos)));
        }
    }
    return pages;
}

std::string ResolveCsDataPath(const CSData& data, const std::string& baseDir, cocos2d::ui::TextureResType* outType) {
    const auto texType = static_cast<cocos2d::ui::TextureResType>(data.resourcetype());
    if (outType) *outType = texType;
    if (!data.has_path() || data.path().empty()) return {};
    return (texType == cocos2d::ui::UI_TEX_TYPE_PLIST) ? NormalizeAssetPath(data.path())
                                                       : ResolveLocalAssetPath(data.path(), baseDir);
}

bool CanLoadWidgetTexture(const std::string& path, cocos2d::ui::TextureResType rt) {
    if (path.empty()) return false;
    if (rt == cocos2d::ui::UI_TEX_TYPE_PLIST) {
        auto* sfc = ax::SpriteFrameCache::getInstance();
        return sfc && sfc->getSpriteFrameByName(path.c_str()) != nullptr;
    }
    return DoesAssetOrTextureVariantExist(path) || ProbeAndLoadTextureAcrossRoots(path, std::string()) != nullptr;
}

template <typename Fn>
void WithResolvedCsData(bool hasData, const CSData& data, const std::string& baseDir, Fn&& apply,
                        bool requireLoadable = true, ax::Node* ownerNode = nullptr) {
    if (!hasData) return;
    cocos2d::ui::TextureResType rt = cocos2d::ui::UI_TEX_TYPE_LOCAL;
    const std::string           p  = ResolveCsDataPath(data, baseDir, &rt);
    if (p.empty()) return;

    auto applyClean = [&](const char* pathStr, cocos2d::ui::TextureResType resType) {
#if !defined(GCLIENT_STANDALONE_BUILD)
        gclient::diagnostics::UiDevToolsServer::clearMissingNodeVisual(ownerNode);
#endif
        apply(pathStr, resType);
    };

    if (!requireLoadable || CanLoadWidgetTexture(p, rt)) {
        applyClean(p.c_str(), rt);
        return;
    }
    if (auto* sfc = ax::SpriteFrameCache::getInstance()) {
        if (sfc->getSpriteFrameByName(p.c_str()) != nullptr) {
            applyClean(p.c_str(), cocos2d::ui::UI_TEX_TYPE_PLIST);
            return;
        }
        const size_t slash = p.find_last_of("/\\");
        if (slash != std::string::npos && slash + 1 < p.size()) {
            const std::string base = p.substr(slash + 1);
            if (sfc->getSpriteFrameByName(base.c_str()) != nullptr) {
                applyClean(base.c_str(), cocos2d::ui::UI_TEX_TYPE_PLIST);
                return;
            }
        }
    }
#if !defined(GCLIENT_STANDALONE_BUILD)
    if (ownerNode && !gclient::diagnostics::UiDevToolsServer::isPlaceholderEditorAsset(p)) {
        gclient::diagnostics::UiDevToolsServer::tagMissingNodeVisual(
            ownerNode, (rt == cocos2d::ui::UI_TEX_TYPE_PLIST) ? "pb_plist_frame" : "pb_local_tex", p);
    }
#endif
}

cocos2d::ccColor3B MakeOptColor3B(bool hasR, int32_t r, bool hasG, int32_t g, bool hasB, int32_t b) {
    return cocos2d::ccc3(static_cast<GLubyte>(hasR ? r : 255),
                         static_cast<GLubyte>(hasG ? g : 255),
                         static_cast<GLubyte>(hasB ? b : 255));
}

cocos2d::CCRect MakeOptCapInsets(const CSOptions& opt) {
    return cocos2d::CCRect(opt.has_capinsetsx() ? opt.capinsetsx() : 0.0f,
                           opt.has_capinsetsy() ? opt.capinsetsy() : 0.0f,
                           opt.has_capinsetswidth() ? opt.capinsetswidth() : 0.0f,
                           opt.has_capinsetsheight() ? opt.capinsetsheight() : 0.0f);
}

cocos2d::ui::Margin MakeOptMargin(const CSLayoutParameter& lp) {
    return cocos2d::ui::Margin(lp.has_marginleft() ? lp.marginleft() : 0.0f,
                               lp.has_margintop() ? lp.margintop() : 0.0f,
                               lp.has_marginright() ? lp.marginright() : 0.0f,
                               lp.has_margindown() ? lp.margindown() : 0.0f);
}

std::string ResolveDefaultVietnameseTtf() {
    for (const char* cand : {"UTM-Cafeta.ttf", "fonts/UTM-Cafeta.ttf", "FZY4JW--GB1-0.ttf", "fonts/FZY4JW--GB1-0.ttf"}) {
        if (DoesExactAssetFileExist(cand)) return cand;
    }
    return {};
}

std::string ResolveGuiFontName(const std::string& rawFont, const std::string& baseDir = {}) {
    if (!rawFont.empty()) {
        const std::string resolved = ResolveLocalAssetPath(rawFont, baseDir);
        if (DoesExactAssetFileExist(resolved)) return resolved;
        if (rawFont.find('/') == std::string::npos && rawFont.find('\\') == std::string::npos) {
            const std::string inFonts = ResolveLocalAssetPath("fonts/" + rawFont, std::string());
            if (DoesExactAssetFileExist(inFonts)) return inFonts;
            if (!endsWithAsciiCI(rawFont, ".ttf") && !endsWithAsciiCI(rawFont, ".otf") && !endsWithAsciiCI(rawFont, ".fnt")) {
                const std::string withTtf = rawFont + ".ttf";
                if (DoesExactAssetFileExist(withTtf)) return withTtf;
                const std::string inFontsTtf = "fonts/" + withTtf;
                if (DoesExactAssetFileExist(inFontsTtf)) return inFontsTtf;
            }
        }
        if (endsWithAsciiCI(rawFont, ".fnt")) return rawFont;
    }
    const std::string fallbackVn = ResolveDefaultVietnameseTtf();
    return fallbackVn.empty() ? rawFont : fallbackVn;
}

void FitButtonTitleToBounds(cocos2d::ui::Button* button) {
    if (!button) return;
    auto* titleRenderer = button->getTitleRenderer();
    if (!titleRenderer || button->getTitleText().empty()) return;

    const cocos2d::CCSize btnSize = button->getContentSize();
    if (btnSize.width <= 28.0f || btnSize.height <= 14.0f) return;

    float leftIconRightEdge = 0.0f;
    for (auto* childObj : button->getChildren()) {
        auto* childNode = dynamic_cast<ax::Node*>(childObj);
        if (!childNode || childNode == titleRenderer || !childNode->isVisible() || childNode->getLocalZOrder() < 0) continue;
        const auto  csz = childNode->getContentSize();
        const float cw  = csz.width * std::abs(childNode->getScaleX());
        const float ch  = csz.height * std::abs(childNode->getScaleY());
        if (cw <= 4.0f || cw >= btnSize.width * 0.6f || ch <= 4.0f) continue;
        const float leftEdge  = childNode->getPositionX() - cw * childNode->getAnchorPoint().x;
        const float rightEdge = leftEdge + cw;
        if (leftEdge >= -8.0f && rightEdge <= btnSize.width * 0.45f) {
            leftIconRightEdge = std::max(leftIconRightEdge, rightEdge);
        }
    }

    titleRenderer->setScale(1.0f);
    const float rawTextW = titleRenderer->getContentSize().width;
    if (rawTextW <= 1.0f) return;

    const float padLeft = (leftIconRightEdge > 0.0f) ? (leftIconRightEdge + 4.0f) : 8.0f;
    const float availW  = std::max(24.0f, btnSize.width - padLeft - 8.0f);
    if (leftIconRightEdge > 0.0f && (btnSize.width * 0.5f - rawTextW * 0.5f) < padLeft) {
        titleRenderer->setPositionX(padLeft + availW * 0.5f);
    }
    if (rawTextW > availW) titleRenderer->setScale(std::clamp(availW / rawTextW, 0.58f, 1.0f));
}

template <typename Scale9WidgetT>
void ApplyScale9CapAndSize(Scale9WidgetT* widget, const CSOptions& opt) {
    if (!widget || !opt.has_scale9enable() || !opt.scale9enable()) return;
    widget->setCapInsets(MakeOptCapInsets(opt));
    if (opt.has_scale9width() && opt.has_scale9height() && opt.scale9width() > 0.0f && opt.scale9height() > 0.0f) {
        widget->setContentSize(cocos2d::CCSize(opt.scale9width(), opt.scale9height()));
    } else if ((!opt.has_ignoresize() || !opt.ignoresize()) &&
               opt.has_width() && opt.has_height() && opt.width() > 0.0f && opt.height() > 0.0f) {
        widget->setContentSize(cocos2d::CCSize(opt.width(), opt.height()));
    }
}

void ApplyUnloadedPlaceholderSize(cocos2d::ui::Widget* widget, bool hasDataWithPath, const CSOptions& opt) {
    if (!widget || !hasDataWithPath || !widget->getContentSize().equals(cocos2d::CCSizeZero)) return;
    if (!opt.has_width() || !opt.has_height() || opt.width() <= 0.0f || opt.height() <= 0.0f) return;
    const bool pbIgnoreSize = opt.has_ignoresize() ? opt.ignoresize() : true;
    const bool pbScale9     = opt.has_scale9enable() && opt.scale9enable();
    widget->ignoreContentAdaptWithSize(false);
    widget->setContentSize(cocos2d::CCSize(opt.width(), opt.height()));
    if (pbIgnoreSize && !pbScale9) widget->setCallbackType("pb_placeholder_ignore_size");
}

void SyncPercentSizeAndPosition(cocos2d::ui::Widget* widget, const CSOptions& opt, bool onlyWhenPercentMode,
                                const cocos2d::CCPoint& parentAnchorOffset) {
    if (!widget) return;
    const bool applySize = onlyWhenPercentMode ? (opt.has_sizetype() && opt.sizetype() == 1)
                                               : (opt.has_sizepercentx() || opt.has_sizepercenty());
    if (applySize) {
        widget->setSizePercent(cocos2d::CCPoint(opt.has_sizepercentx() ? opt.sizepercentx() : 0.0f,
                                                opt.has_sizepercenty() ? opt.sizepercenty() : 0.0f));
        if (onlyWhenPercentMode) {
            if (auto* childLayout = dynamic_cast<cocos2d::ui::Layout*>(widget)) TriggerLayoutPass(childLayout);
        }
    }

    const bool applyPos = onlyWhenPercentMode ? (opt.has_positiontype() && opt.positiontype() == 1)
                                              : (opt.has_positionpercentx() || opt.has_positionpercenty());
    if (applyPos) {
        const float rawPctX = opt.has_positionpercentx() ? opt.positionpercentx() : 0.0f;
        const float rawPctY = opt.has_positionpercenty() ? opt.positionpercenty() : 0.0f;
        widget->setPositionPercent(cocos2d::CCPoint(
            rawPctX + (onlyWhenPercentMode ? parentAnchorOffset.x : 0.0f),
            rawPctY + (onlyWhenPercentMode ? parentAnchorOffset.y : 0.0f)));
    }

    if (onlyWhenPercentMode && (applySize || applyPos)) {
        if (auto* parentWidget = dynamic_cast<cocos2d::ui::Widget*>(widget->getParent())) {
            const auto pSize = parentWidget->getContentSize();
            if (pSize.width > 0.0f && pSize.height > 0.0f) widget->updateSizeAndPosition(pSize);
        }
    }
}

void ApplyBaseWidgetOptions(cocos2d::ui::Widget* widget, const CSOptions& opt) {
    if (!widget) return;
    if (opt.has_ignoresize()) widget->ignoreContentAdaptWithSize(opt.ignoresize());
    if (opt.has_sizetype()) widget->setSizeType(static_cast<cocos2d::ui::SizeType>(opt.sizetype()));
    if (opt.has_positiontype()) widget->setPositionType(static_cast<cocos2d::ui::PositionType>(opt.positiontype()));

    if (opt.has_width() || opt.has_height()) {
        const auto cur = widget->getContentSize();
        widget->setContentSize(cocos2d::CCSize(opt.has_width() ? opt.width() : cur.width,
                                               opt.has_height() ? opt.height() : cur.height));
    }
    SyncPercentSizeAndPosition(widget, opt, /*onlyWhenPercentMode=*/false);

    if (opt.has_tag()) widget->setTag(opt.tag());
    if (opt.has_actiontag()) widget->setActionTag(opt.actiontag());
    if (opt.has_touchable()) widget->setTouchEnabled(opt.touchable());
    if (opt.has_name()) widget->setName(opt.name().c_str());

    widget->setPosition(cocos2d::CCPoint(opt.has_x() ? static_cast<float>(opt.x()) : 0.0f,
                                         opt.has_y() ? static_cast<float>(opt.y()) : 0.0f));

    if (opt.has_scalex()) widget->setScaleX(opt.scalex());
    if (opt.has_scaley()) widget->setScaleY(opt.scaley());
    if (opt.has_rotation()) widget->setRotation(opt.rotation());
    if (opt.has_visible()) widget->setVisible(opt.visible());
    if (opt.has_zorder()) widget->setLocalZOrder(opt.zorder());
    if (dynamic_cast<cocos2d::ui::ImageView*>(widget) == nullptr) {
        if (opt.has_flipx()) widget->setFlippedX(opt.flipx());
        if (opt.has_flipy()) widget->setFlippedY(opt.flipy());
    }

    if (opt.has_anchorpointx() || opt.has_anchorpointy()) {
        const auto curAnchor = widget->getAnchorPoint();
        widget->setAnchorPoint(cocos2d::CCPoint(opt.has_anchorpointx() ? opt.anchorpointx() : curAnchor.x,
                                                opt.has_anchorpointy() ? opt.anchorpointy() : curAnchor.y));
    }
    if (opt.has_opacity()) widget->setOpacity(static_cast<GLubyte>(opt.opacity()));
    if (opt.has_colorr() || opt.has_colorg() || opt.has_colorb()) {
        widget->setColor(MakeOptColor3B(opt.has_colorr(), opt.colorr(),
                                        opt.has_colorg(), opt.colorg(),
                                        opt.has_colorb(), opt.colorb()));
    }

    if (opt.has_layoutparameter()) {
        const CSLayoutParameter& lp = opt.layoutparameter();
        if (lp.type() == 1) {
            auto* linear = cocos2d::ui::LinearLayoutParameter::create();
            if (lp.has_gravity()) linear->setGravity(static_cast<cocos2d::ui::LinearGravity>(lp.gravity()));
            linear->setMargin(MakeOptMargin(lp));
            widget->setLayoutParameter(linear);
        } else if (lp.type() == 2) {
            auto* rel = cocos2d::ui::RelativeLayoutParameter::create();
            if (lp.has_relativename()) rel->setRelativeName(lp.relativename().c_str());
            if (lp.has_relativetoname()) rel->setRelativeToWidgetName(lp.relativetoname().c_str());
            if (lp.has_align()) rel->setAlign(static_cast<cocos2d::ui::RelativeAlign>(lp.align()));
            rel->setMargin(MakeOptMargin(lp));
            widget->setLayoutParameter(rel);
        }
    }
}

void ApplyLayoutOptions(cocos2d::ui::Layout* layout, const CSOptions& opt, const std::string& baseDir) {
    if (!layout) return;
    if (opt.has_clipable()) layout->setClippingEnabled(opt.clipable());
    if (opt.has_colortype()) {
        layout->setBackGroundColorType(static_cast<cocos2d::ui::LayoutBackGroundColorType>(opt.colortype()));
    }
    if (opt.has_bgcolorr() || opt.has_bgcolorg() || opt.has_bgcolorb()) {
        layout->setBackGroundColor(MakeOptColor3B(opt.has_bgcolorr(), opt.bgcolorr(),
                                                  opt.has_bgcolorg(), opt.bgcolorg(),
                                                  opt.has_bgcolorb(), opt.bgcolorb()));
    }
    if (opt.has_bgstartcolorr() || opt.has_bgendcolorr()) {
        layout->setBackGroundColor(
            MakeOptColor3B(opt.has_bgstartcolorr(), opt.bgstartcolorr(),
                           opt.has_bgstartcolorg(), opt.bgstartcolorg(),
                           opt.has_bgstartcolorb(), opt.bgstartcolorb()),
            MakeOptColor3B(opt.has_bgendcolorr(), opt.bgendcolorr(),
                           opt.has_bgendcolorg(), opt.bgendcolorg(),
                           opt.has_bgendcolorb(), opt.bgendcolorb()));
    }
    if (opt.has_vectorx() || opt.has_vectory()) {
        layout->setBackGroundColorVector(cocos2d::CCPoint(
            opt.has_vectorx() ? opt.vectorx() : 0.0f, opt.has_vectory() ? opt.vectory() : -1.0f));
    }
    if (opt.has_bgcoloropacity()) layout->setBackGroundColorOpacity(static_cast<GLubyte>(opt.bgcoloropacity()));
    if (opt.has_backgroundscale9enable()) layout->setBackGroundImageScale9Enabled(opt.backgroundscale9enable());
    WithResolvedCsData(opt.has_backgroundimagedata(), opt.backgroundimagedata(), baseDir,
                       [&](const char* p, auto rt) { layout->setBackGroundImage(p, rt); },
                       /*requireLoadable=*/true, layout);
    if (opt.has_backgroundscale9enable() && opt.backgroundscale9enable()) {
        layout->setBackGroundImageCapInsets(MakeOptCapInsets(opt));
    }
    if (opt.has_layouttype()) layout->setLayoutType(static_cast<cocos2d::ui::LayoutType>(opt.layouttype()));
    if (opt.has_adaptscreen() && opt.adaptscreen()) {
        layout->setContentSize(ax::Director::getInstance()->getWinSize());
    }
}

ax::Texture2D* GetOrCreateTransparentPlaceholderTex() {
    auto* dir = ax::Director::getInstance();
    if (!dir || !dir->getRenderer()) return nullptr;
    auto* tc = dir->getTextureCache();
    if (!tc) return nullptr;
    constexpr std::string_view kKey = "/kestrel-transparent-2x2";
    if (auto* existing = tc->getTextureForKey(kKey)) return existing;
    unsigned char texels[16] = {0};
    auto* img = new ax::Image();
    ax::Texture2D* tex = img->initWithRawData(texels, sizeof(texels), 2, 2, 8) ? tc->addImage(img, kKey) : nullptr;
    img->release();
    return tex;
}

void ReplaceWhiteWithTransparentIfUnloaded(ax::ui::Scale9Sprite* s9) {
    if (!s9) return;
    if (ax::Texture2D* trans = GetOrCreateTransparentPlaceholderTex()) {
        const auto prevType = s9->getRenderingType();
        s9->initWithTexture(trans, ax::Rect(0.0f, 0.0f, 2.0f, 2.0f));
        s9->setRenderingType(prevType);
    }
}

void SetScale9SafeRendererFlip(ax::Node* vr, bool hasFlipX, bool flipX, bool hasFlipY, bool flipY) {
    if (!vr) return;
    if (auto* sp = dynamic_cast<ax::Sprite*>(vr)) {
        if (hasFlipX) sp->setFlippedX(false);
        if (hasFlipY) sp->setFlippedY(false);
    }
    if (hasFlipX) {
        const float magX = std::abs(vr->getScaleX());
        vr->setScaleX(flipX ? -(magX > 1e-5f ? magX : 1.0f) : (magX > 1e-5f ? magX : 1.0f));
    }
    if (hasFlipY) {
        const float magY = std::abs(vr->getScaleY());
        vr->setScaleY(flipY ? -(magY > 1e-5f ? magY : 1.0f) : (magY > 1e-5f ? magY : 1.0f));
    }
}

void ApplyButtonOptions(cocos2d::ui::Button* button, const CSOptions& opt, const std::string& baseDir) {
    if (!button) return;
    if (opt.has_scale9enable()) button->setScale9Enabled(opt.scale9enable());

    WithResolvedCsData(opt.has_normaldata(), opt.normaldata(), baseDir,
                       [&](const char* p, auto rt) { button->loadTextureNormal(p, rt); }, true, button);
    WithResolvedCsData(opt.has_presseddata(), opt.presseddata(), baseDir,
                       [&](const char* p, auto rt) { button->loadTexturePressed(p, rt); });
    WithResolvedCsData(opt.has_disbleddata(), opt.disbleddata(), baseDir,
                       [&](const char* p, auto rt) { button->loadTextureDisabled(p, rt); });

    if (button->getNormalFile().file.empty())   ReplaceWhiteWithTransparentIfUnloaded(button->getRendererNormal());
    if (button->getPressedFile().file.empty())  ReplaceWhiteWithTransparentIfUnloaded(button->getRendererClicked());
    if (button->getDisabledFile().file.empty()) ReplaceWhiteWithTransparentIfUnloaded(button->getRendererDisabled());

    ApplyScale9CapAndSize(button, opt);
    ApplyUnloadedPlaceholderSize(button, opt.has_normaldata() && !opt.normaldata().path().empty(), opt);

    const std::string resolvedBtnFont = ResolveGuiFontName(opt.has_fontname() ? opt.fontname() : std::string(), baseDir);
    if (!resolvedBtnFont.empty()) button->setTitleFontName(resolvedBtnFont.c_str());
    if (opt.has_fontsize()) button->setTitleFontSize(static_cast<float>(opt.fontsize()));
    if (opt.has_text()) button->setTitleText(PbGuiLoader::NormalizeVietnameseUiText(opt.text()));
    if (opt.has_textcolorr() || opt.has_textcolorg() || opt.has_textcolorb()) {
        button->setTitleColor(MakeOptColor3B(opt.has_textcolorr(), opt.textcolorr(),
                                             opt.has_textcolorg(), opt.textcolorg(),
                                             opt.has_textcolorb(), opt.textcolorb()));
    }
}

void ApplyCheckBoxOptions(cocos2d::ui::CheckBox* cb, const CSOptions& opt, const std::string& baseDir) {
    if (!cb) return;
    WithResolvedCsData(opt.has_backgroundboxdata(), opt.backgroundboxdata(), baseDir,
                       [&](const char* p, auto rt) { cb->loadTextureBackGround(p, rt); }, true, cb);
    WithResolvedCsData(opt.has_backgroundboxselecteddata(), opt.backgroundboxselecteddata(), baseDir,
                       [&](const char* p, auto rt) { cb->loadTextureBackGroundSelected(p, rt); });
    WithResolvedCsData(opt.has_frontcrossdata(), opt.frontcrossdata(), baseDir,
                       [&](const char* p, auto rt) { cb->loadTextureFrontCross(p, rt); });
    WithResolvedCsData(opt.has_backgroundboxdisableddata(), opt.backgroundboxdisableddata(), baseDir,
                       [&](const char* p, auto rt) { cb->loadTextureBackGroundDisabled(p, rt); });
    WithResolvedCsData(opt.has_frontcrossdisableddata(), opt.frontcrossdisableddata(), baseDir,
                       [&](const char* p, auto rt) { cb->loadTextureFrontCrossDisabled(p, rt); });
}

void ApplyImageViewOptions(cocos2d::ui::ImageView* img, const CSOptions& opt, const std::string& baseDir) {
    if (!img) return;
    WithResolvedCsData(opt.has_filenamedata(), opt.filenamedata(), baseDir,
                       [&](const char* p, auto rt) { img->loadTexture(p, rt); }, true, img);
    if (img->getRenderFile().file.empty()) {
        ReplaceWhiteWithTransparentIfUnloaded(dynamic_cast<ax::ui::Scale9Sprite*>(img->getVirtualRenderer()));
    }
    if (opt.has_scale9enable()) {
        img->setScale9Enabled(opt.scale9enable());
        ApplyScale9CapAndSize(img, opt);
    }
    if (opt.has_flipx() || opt.has_flipy()) {
        SetScale9SafeRendererFlip(img->getVirtualRenderer(), opt.has_flipx(), opt.flipx(), opt.has_flipy(), opt.flipy());
    }
    ApplyUnloadedPlaceholderSize(img, opt.has_filenamedata() && !opt.filenamedata().path().empty(), opt);
}

void ApplyLabelOptions(cocos2d::ui::Label* label, const CSOptions& opt) {
    if (!label) return;
    if (opt.has_touchscaleenable()) label->setTouchScaleChangeEnabled(opt.touchscaleenable());
    const int fontSize = (opt.has_fontsize() && opt.fontsize() > 0) ? opt.fontsize() : 20;
    const std::string resolvedLblFont = ResolveGuiFontName(opt.has_fontname() ? opt.fontname() : std::string());
    if (!resolvedLblFont.empty()) label->setFontName(resolvedLblFont);
    if (opt.has_fontsize()) label->setFontSize(opt.fontsize());
    if (opt.has_halignment()) label->setTextHorizontalAlignment(static_cast<cocos2d::CCTextAlignment>(opt.halignment()));
    if (opt.has_valignment()) label->setTextVerticalAlignment(static_cast<cocos2d::CCVerticalTextAlignment>(opt.valignment()));
    if (opt.has_text()) label->setString(PbGuiLoader::NormalizeVietnameseUiText(opt.text()));

    const bool  optIgnoreSize = opt.has_ignoresize() ? opt.ignoresize() : true;
    float       areaW         = opt.has_areawidth() ? opt.areawidth() : 0.0f;
    float       areaH         = opt.has_areaheight() ? opt.areaheight() : 0.0f;
    const float optW          = opt.has_width() ? opt.width() : 0.0f;
    const float optH          = opt.has_height() ? opt.height() : 0.0f;
    if (!optIgnoreSize && areaW <= 0.0f && optW > 0.0f) areaW = optW;
    if (!optIgnoreSize && areaH <= 0.0f && optH > 0.0f) areaH = optH;

    auto syncTtfRenderer = [&](float dimW, float dimH, float scale) {
        if (auto* ttf = dynamic_cast<ax::Label*>(label->getVirtualRenderer())) {
            ttf->setLineBreakWithoutSpace(false);
            ttf->setDimensions(dimW, dimH);
            ttf->setScaleX(scale);
            ttf->setScaleY(scale);
        }
    };

    const float refHeight = (areaH > 0.0f) ? areaH : optH;
    if (areaW > 0.0f && refHeight > static_cast<float>(fontSize) * 1.6f) {
        const float effectiveW  = std::max(areaW, static_cast<float>(fontSize) * 4.5f);
        const float narrowScale = (areaW < static_cast<float>(fontSize) * 3.4f) ? 0.85f : 1.0f;
        label->ignoreContentAdaptWithSize(true);
        label->setTextAreaSize(cocos2d::CCSize(effectiveW, 0.0f));
        syncTtfRenderer(effectiveW, 0.0f, narrowScale);
    } else if (!optIgnoreSize && areaW > 0.0f && areaH > 0.0f) {
        label->ignoreContentAdaptWithSize(false);
        label->setTextAreaSize(cocos2d::CCSize(areaW, areaH));
        label->setContentSize(cocos2d::CCSize(areaW, areaH));
        syncTtfRenderer(areaW, areaH, 1.0f);
    } else {
        label->ignoreContentAdaptWithSize(true);
        label->setTextAreaSize(cocos2d::CCSizeZero);
        syncTtfRenderer(0.0f, 0.0f, 1.0f);
    }
}

void ApplyLabelAtlasOptions(cocos2d::ui::LabelAtlas* atlas, const CSOptions& opt, const std::string& baseDir) {
    if (!atlas) return;
    const int itemW = opt.has_itemwidth() ? opt.itemwidth() : 0;
    const int itemH = opt.has_itemheight() ? opt.itemheight() : 0;
    if (itemW <= 0 || itemH <= 0) {
        if (opt.has_charmapfiledata() || opt.has_charmapfile()) {
            LogGuiWarnFmt("%s", "Skipping LabelAtlas::setProperty because itemWidth/itemHeight <= 0");
        }
        return;
    }

    const std::string rawCharMap =
        (opt.has_charmapfiledata() && opt.charmapfiledata().has_path())
            ? opt.charmapfiledata().path()
            : (opt.has_charmapfile() ? opt.charmapfile() : std::string());
    if (rawCharMap.empty()) return;

    std::string           resolvedTexPath;
    cocos2d::CCTexture2D* tex = ProbeAndLoadTextureAcrossRoots(rawCharMap, baseDir, &resolvedTexPath);
    if (!tex) {
        LogGuiWarnFmt("Skipping LabelAtlas::setProperty: missing charMap texture '%s' (base '%s')",
                      rawCharMap.c_str(), baseDir.c_str());
        return;
    }

    const cocos2d::CCSize texSize = tex->getContentSize();
    if (!std::isfinite(texSize.width) || !std::isfinite(texSize.height) ||
        static_cast<int>(texSize.width) < itemW || static_cast<int>(texSize.height) < itemH) {
        LogGuiWarnFmt("Skipping LabelAtlas::setProperty: charMap '%s' (%0.1fx%0.1f) smaller than cell (%dx%d)",
                      rawCharMap.c_str(), texSize.width, texSize.height, itemW, itemH);
        return;
    }

    if (resolvedTexPath.empty()) resolvedTexPath = ResolveLocalAssetPath(rawCharMap, baseDir);
    if (auto* fu = ax::FileUtils::getInstance()) {
        if (auto* texCache = ax::Director::getInstance()->getTextureCache()) {
            const std::string expectedKey = fu->fullPathForFilename(resolvedTexPath);
            if (!expectedKey.empty()) TextureCacheAccessor::AliasTextureKey(texCache, expectedKey, tex);
        }
    }

    const std::string startChar = (opt.has_startcharmap() && !opt.startcharmap().empty()) ? opt.startcharmap() : "0";
    atlas->setProperty(opt.has_stringvalue() ? opt.stringvalue() : "", resolvedTexPath, itemW, itemH, startChar);
}

void ApplyLabelBMFontOptions(cocos2d::ui::LabelBMFont* bmfont, const CSOptions& opt, const std::string& baseDir) {
    if (!bmfont) return;
    bool fntReady = false;
    if (opt.has_filenamedata() && opt.filenamedata().has_path() && !opt.filenamedata().path().empty()) {
        const std::string rawFnt = opt.filenamedata().path();
        std::string       chosenFnt;
        unsigned long     fntSize = 0;
        unsigned char*    fntData = nullptr;
        for (const std::string& cand : BuildRelativeCandidatePaths(rawFnt, baseDir)) {
            if (!DoesExactAssetFileExist(cand)) continue;
            fntData = LoadAndDecryptFileData(cand, &fntSize, nullptr);
            if (fntData && fntSize > 0) { chosenFnt = cand; break; }
            delete[] fntData;
            fntData = nullptr;
            fntSize = 0;
        }

        if (!fntData || fntSize == 0) {
            delete[] fntData;
            LogGuiWarnFmt("Skipping LabelBMFont::setFntFile: missing or empty .fnt '%s' (base '%s')",
                          rawFnt.c_str(), baseDir.c_str());
            return;
        }

        const std::vector<std::string> pageFiles = ExtractFntPageFiles(fntData, static_cast<size_t>(fntSize));
        delete[] fntData;
        if (pageFiles.empty()) {
            LogGuiWarnFmt("Skipping LabelBMFont::setFntFile: no bitmap page entries in '%s'", chosenFnt.c_str());
            return;
        }

        const std::string fntDir   = ExtractDirectoryPrefix(chosenFnt);
        auto*             fu       = ax::FileUtils::getInstance();
        auto*             texCache = ax::Director::getInstance()->getTextureCache();
        for (const std::string& pageFile : pageFiles) {
            cocos2d::CCTexture2D* pageTex = ProbeAndLoadTextureAcrossRoots(pageFile, fntDir);
            if (!pageTex) {
                LogGuiWarnFmt("Skipping LabelBMFont::setFntFile: missing page texture '%s' for '%s'",
                              pageFile.c_str(), chosenFnt.c_str());
                return;
            }
            if (fu && texCache) {
                const std::string expectedAtlasKey = fu->fullPathFromRelativeFile(pageFile, chosenFnt);
                if (!expectedAtlasKey.empty()) TextureCacheAccessor::AliasTextureKey(texCache, expectedAtlasKey, pageTex);
            }
        }
        bmfont->setFntFile(chosenFnt.c_str());
        fntReady = true;
    }
    if (fntReady && opt.has_text()) bmfont->setString(opt.text().c_str());
}

void ApplyLoadingBarOptions(cocos2d::ui::LoadingBar* bar, const CSOptions& opt, const std::string& baseDir) {
    if (!bar) return;
    const cocos2d::CCSize preLoadSize  = bar->getContentSize();
    const bool            scale9Enable = opt.has_scale9enable() && opt.scale9enable();

    float targetW = (scale9Enable && opt.has_scale9width() && opt.scale9width() > 0.0f) ? opt.scale9width()
                  : (opt.has_width() && opt.width() > 0.0f) ? opt.width()
                  : (opt.has_length() && opt.length() > 0.0f) ? opt.length()
                  : preLoadSize.width;
    float targetH = (scale9Enable && opt.has_scale9height() && opt.scale9height() > 0.0f) ? opt.scale9height()
                  : (opt.has_height() && opt.height() > 0.0f) ? opt.height()
                  : preLoadSize.height;

    if (opt.has_scale9enable()) bar->setScale9Enabled(scale9Enable);
    WithResolvedCsData(opt.has_texturedata(), opt.texturedata(), baseDir,
                       [&](const char* p, auto rt) { bar->loadTexture(p, rt); }, true, bar);

    if (scale9Enable) {
        bar->setScale9Enabled(true);
        bar->setCapInsets(MakeOptCapInsets(opt));
        const auto cur = bar->getContentSize();
        if (targetW <= 0.0f && cur.width > 0.0f) targetW = cur.width;
        if (targetH <= 0.0f && cur.height > 0.0f) targetH = cur.height;
        bar->setContentSize(cocos2d::CCSize(targetW, targetH));
    } else if (!(opt.has_ignoresize() ? opt.ignoresize() : true) && (targetW > 0.0f || targetH > 0.0f)) {
        const auto cur = bar->getContentSize();
        bar->ignoreContentAdaptWithSize(false);
        bar->setContentSize(cocos2d::CCSize((targetW > 0.0f) ? targetW : cur.width,
                                            (targetH > 0.0f) ? targetH : cur.height));
    }

    if (opt.has_direction()) {
        bar->setDirection(static_cast<cocos2d::ui::LoadingBarType>(static_cast<int>(opt.direction())));
    }
    if (opt.has_percent()) bar->setPercent(opt.percent());
}

void ApplySliderOptions(cocos2d::ui::Slider* slider, const CSOptions& opt, const std::string& baseDir) {
    if (!slider) return;
    if (opt.has_bartexturescale9enable()) slider->setScale9Enabled(opt.bartexturescale9enable());

    if (opt.has_barfilenamedata()) {
        WithResolvedCsData(true, opt.barfilenamedata(), baseDir,
                           [&](const char* p, auto rt) { slider->loadBarTexture(p, rt); });
    } else if (opt.has_barfilename() && !opt.barfilename().empty()) {
        slider->loadBarTexture(ResolveLocalAssetPath(opt.barfilename(), baseDir).c_str());
    }
    WithResolvedCsData(opt.has_ballnormaldata(), opt.ballnormaldata(), baseDir,
                       [&](const char* p, auto rt) { slider->loadSlidBallTextureNormal(p, rt); });
    WithResolvedCsData(opt.has_ballpresseddata(), opt.ballpresseddata(), baseDir,
                       [&](const char* p, auto rt) { slider->loadSlidBallTexturePressed(p, rt); });
    WithResolvedCsData(opt.has_balldisableddata(), opt.balldisableddata(), baseDir,
                       [&](const char* p, auto rt) { slider->loadSlidBallTextureDisabled(p, rt); });
    WithResolvedCsData(opt.has_progressbardata(), opt.progressbardata(), baseDir,
                       [&](const char* p, auto rt) { slider->loadProgressBarTexture(p, rt); });

    if (opt.has_bartexturescale9enable() && opt.bartexturescale9enable() && opt.has_length()) {
        slider->setContentSize(cocos2d::CCSize(opt.length(), slider->getContentSize().height));
    }
    if (opt.has_percent()) slider->setPercent(opt.percent());
}

void ApplyTextFieldOptions(cocos2d::ui::TextField* tf, const CSOptions& opt) {
    if (!tf) return;
    if (opt.has_touchsizewidth() && opt.has_touchsizeheight() &&
        opt.touchsizewidth() > 0.0f && opt.touchsizeheight() > 0.0f) {
        tf->setTouchAreaEnabled(true);
        tf->setTouchSize(cocos2d::CCSize(opt.touchsizewidth(), opt.touchsizeheight()));
    }
    const std::string resolvedTfFont = ResolveGuiFontName(opt.has_fontname() ? opt.fontname() : std::string());
    if (!resolvedTfFont.empty()) tf->setFontName(resolvedTfFont);
    if (opt.has_fontsize()) tf->setFontSize(opt.fontsize());
    if (opt.has_placeholder()) tf->setPlaceHolder(PbGuiLoader::NormalizeVietnameseUiText(opt.placeholder()));
    if (opt.has_text()) tf->setString(PbGuiLoader::NormalizeVietnameseUiText(opt.text()));
    if (opt.has_maxlengthenable()) {
        tf->setMaxLengthEnabled(opt.maxlengthenable());
        if (opt.maxlengthenable() && opt.has_maxlength()) tf->setMaxLength(opt.maxlength());
    }
    if (opt.has_passwordenable()) {
        tf->setPasswordEnabled(opt.passwordenable());
        if (opt.passwordenable() && opt.has_passwordstyletext()) {
            tf->setPasswordStyleText(opt.passwordstyletext().c_str());
        }
    }
}

void ApplyScrollViewOptions(cocos2d::ui::ScrollView* sv, const CSOptions& opt, const std::string& baseDir) {
    if (!sv) return;
    ApplyLayoutOptions(sv, opt, baseDir);
    if (opt.has_direction()) sv->setDirection(static_cast<cocos2d::ui::SCROLLVIEW_DIR>(static_cast<int>(opt.direction())));
    if (opt.has_innerwidth() && opt.has_innerheight()) {
        sv->setInnerContainerSize(cocos2d::CCSize(opt.innerwidth(), opt.innerheight()));
    }
    if (opt.has_bounceenable()) sv->setBounceEnabled(opt.bounceenable());
    sv->setScrollBarEnabled(false);
}

void ApplyListViewOptions(cocos2d::ui::ListView* lv, const CSOptions& opt, const std::string& baseDir) {
    if (!lv) return;
    ApplyScrollViewOptions(lv, opt, baseDir);
    if (opt.has_gravity()) lv->setGravity(static_cast<cocos2d::ui::ListViewGravity>(static_cast<int>(opt.gravity())));
    if (opt.has_itemmargin()) lv->setItemsMargin(opt.itemmargin());
}


} // namespace pb_detail
#endif

} // namespace gclient::assets
