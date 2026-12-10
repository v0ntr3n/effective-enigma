#pragma once
// Internal cross-TU declarations shared between AppDelegate.cpp, AppDelegate_Lua.cpp,
// and AppDelegate_Headless.cpp (#13).

#include "AppDelegate.h"
#include "assets/KestrelScriptVFS.h"

#include <atomic>
#include <filesystem>
#include <string>
#include <vector>

struct lua_State;

namespace gclient::app_detail {

extern gclient::vfs::KestrelScriptVFS g_scriptVfs;
extern bool g_scriptVfsMounted;
extern std::atomic<bool> g_validateAssetsOnly;
extern std::atomic<bool> g_headlessServerMode;

void tryMountBundledScriptVfs(const AppConfig& cfg);
int luaKestrelVfsI18nGet(lua_State* L);
std::string getConfiguredWritableDirSnapshot();
void setConfiguredWritableDirSnapshot(std::string dir);
std::vector<std::string> getInitialSearchPathsSnapshot();
void setInitialSearchPathsSnapshot(std::vector<std::string> paths);
bool isHeadlessEnvironmentActive();
void maybeShowWin32AlertPopup(const std::string& titleStr, const std::string& msgStr, bool showAlert);
std::vector<std::filesystem::path> collectOrderedAssetRootPaths(const AppConfig& cfg);
void appendSearchLayer(std::vector<std::string>& searchPaths,
                       const std::filesystem::path& layer,
                       bool highPriority);
int luaLoadDecryptedScriptChunk(lua_State* L);
int gclientLuaLoader(lua_State* L);

} // namespace gclient::app_detail
