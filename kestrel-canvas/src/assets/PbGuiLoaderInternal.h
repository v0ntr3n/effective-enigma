#pragma once
// Internal declarations shared between PbGuiLoader.cpp and PbGuiLoader_Widgets.cpp (#13).

#include "PbGuiLoader.h"
#include "CSGUI.pb.h"
#include "CSScene.pb.h"

#include <string>
#include <string_view>
#include <vector>

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#include "cocos-ext.h"

namespace gclient::assets::pb_detail {

enum class GuiWidgetKind {
    GenericWidget, Button, CheckBox, ImageView, Label, LabelAtlas, LabelBMFont,
    LoadingBar, Slider, TextField, Layout, ScrollView, ListView, PageView,
};

GuiWidgetKind ClassifyWidgetClass(std::string_view cls) noexcept;
void LogGuiWarnFmt(const char* fmt, ...);
std::string ExtractDirectoryPrefix(const std::string& normalizedPath);
std::string JoinBaseAndRelativePath(const std::string& baseDir, const std::string& relPath);
std::vector<std::string> BuildRelativeCandidatePaths(const std::string& rawRelPath, const std::string& baseDir);
bool DoesExactAssetFileExist(const std::string& candidatePath, std::string* outFullPath = nullptr);
bool DoesAssetOrTextureVariantExist(const std::string& candidatePath);
std::string ResolveLocalAssetPath(const std::string& rawRelPath, const std::string& baseDir);
void TriggerLayoutPass(ax::ui::Layout* layout);
cocos2d::CCTexture2D* ProbeAndLoadTextureAcrossRoots(const std::string& rawTexPath, const std::string& baseDir, std::string* outResolvedCand = nullptr);
std::string ExtractXmlKeyStringValue(const std::string& xml, const char* keyName);
bool VerifyValidXmlPlistOnDisk(const std::string& xmlCandidate, std::string* outXmlContent = nullptr);
std::string ResolveCsDataPath(const CSData& data, const std::string& baseDir, cocos2d::ui::TextureResType* outType);
bool CanLoadWidgetTexture(const std::string& path, cocos2d::ui::TextureResType rt);
cocos2d::ccColor3B MakeOptColor3B(bool hasR, int32_t r, bool hasG, int32_t g, bool hasB, int32_t b);
void FitButtonTitleToBounds(cocos2d::ui::Button* button);
void SyncPercentSizeAndPosition(cocos2d::ui::Widget* widget, const CSOptions& opt, bool onlyWhenPercentMode, const cocos2d::CCPoint& parentAnchorOffset = cocos2d::CCPointZero);
void ApplyBaseWidgetOptions(cocos2d::ui::Widget* widget, const CSOptions& opt);
void ApplyLayoutOptions(cocos2d::ui::Layout* layout, const CSOptions& opt, const std::string& baseDir);
void ApplyButtonOptions(cocos2d::ui::Button* button, const CSOptions& opt, const std::string& baseDir);
void ApplyCheckBoxOptions(cocos2d::ui::CheckBox* cb, const CSOptions& opt, const std::string& baseDir);
void ApplyImageViewOptions(cocos2d::ui::ImageView* img, const CSOptions& opt, const std::string& baseDir);
void ApplyLabelOptions(cocos2d::ui::Label* label, const CSOptions& opt);
void ApplyLabelAtlasOptions(cocos2d::ui::LabelAtlas* atlas, const CSOptions& opt, const std::string& baseDir);
void ApplyLabelBMFontOptions(cocos2d::ui::LabelBMFont* bmfont, const CSOptions& opt, const std::string& baseDir);
void ApplyLoadingBarOptions(cocos2d::ui::LoadingBar* bar, const CSOptions& opt, const std::string& baseDir);
void ApplySliderOptions(cocos2d::ui::Slider* slider, const CSOptions& opt, const std::string& baseDir);
void ApplyTextFieldOptions(cocos2d::ui::TextField* tf, const CSOptions& opt);
void ApplyScrollViewOptions(cocos2d::ui::ScrollView* sv, const CSOptions& opt, const std::string& baseDir);
void ApplyListViewOptions(cocos2d::ui::ListView* lv, const CSOptions& opt, const std::string& baseDir);

} // namespace gclient::assets::pb_detail
#endif
