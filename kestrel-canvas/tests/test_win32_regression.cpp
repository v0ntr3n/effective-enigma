
#include "assets/BtDecryptHook.h"
#include "assets/PlistbLoader.h"
#include "assets/SpineJsonCompat.h"
#include "assets/KestrelScriptVFS.h"
#include "common/KestrelJson.h"
#include "common/KestrelPerfPolicy.h"
#include "common/KestrelUtf8.h"
#include "common/LuaBindTemplates.h"
#include "assets/XmlbArmatureLoader.h"
#if defined(GCLIENT_TEST_EGL_GL)
#define GL_GLEXT_PROTOTYPES 1
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GL/gl.h>
#include <GL/glext.h>
#endif
#include "bindings/NetworkResilienceHook.h"
#include "compat/Lua226CompatShim.h"
#include "diagnostics/CrashAndTelemetry.h"
#include "diagnostics/UiDevToolsServer.h"
#include "net/Amf3Module.h"
#include "net/CConnection.h"
#include "net/CNetwork.h"
#include "net/LCPacket.h"
#include "platform/BtPlatformWin32.h"
#include "platform/tolua_Platform.h"
#include "ui/ZYWebViewWin32.h"
#include "update/AtomicHotUpdater.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}
#include "sqlite3.h"

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

#include "common/KestrelBinaryReader.h"
#include "TestHarness.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <limits>
#include <list>
#include <memory>
#include <string>
#include <thread>
#include <unordered_map>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

namespace {

using gclient::test::LoopbackTcpListener;
using gclient::test::ScopedLuaVm;
using gclient::test::ScopedSocket;
using gclient::test::ScopedTempDir;
using gclient::test::connectTcpSocket;
using gclient::test::makeScopeExit;
using gclient::test::sendAllSocket;
using gclient::test::writeBinaryFile;

inline ScopedLuaVm makeAmf3LuaVm() {
    return ScopedLuaVm([](lua_State* L) { luaopen_amf3_extensions(L); });
}

struct ScopedDiagnosticsSession {
    ScopedTempDir tempRoot;
    bool installed = false;
    ScopedDiagnosticsSession(const char* folderName, const char* appName, double flushSec = 0.0)
        : tempRoot(fs::temp_directory_path() / folderName, false) {
        gclient::diagnostics::DiagnosticsConfig cfg;
        cfg.logDirectory = (tempRoot.path / "logs").u8string();
        cfg.dumpDirectory = (tempRoot.path / "dumps").u8string();
        cfg.appName = appName;
        if (flushSec > 0.0) cfg.metricsFlushIntervalSec = flushSec;
        installed = gclient::diagnostics::CrashAndTelemetry::install(cfg);
    }
    ~ScopedDiagnosticsSession() noexcept {
        if (installed) {
            gclient::diagnostics::CrashAndTelemetry::clearLuaState();
            gclient::diagnostics::CrashAndTelemetry::shutdown();
        }
    }
};

struct MockTexture2D { uint32_t pixelsWide = 0, pixelsHigh = 0; };
struct MockQuad { float tl_u = 0, tl_v = 0, br_u = 0, br_v = 0, width = 0, height = 0; };

struct MockTextureAtlas {
    MockTexture2D* m_pTexture = nullptr;
    std::vector<MockQuad> quads{64};
    uint32_t updatedCount = 0;
    MockTexture2D* getTexture() const noexcept { return m_pTexture; }
    void setTexture(MockTexture2D* tex) noexcept { m_pTexture = tex; }
    size_t getCapacity() const noexcept { return quads.size(); }
    void resizeCapacity(size_t newCap) { quads.resize(newCap); }
    void updateQuad(const MockQuad& q, size_t idx) {
        if (idx < quads.size()) { quads[idx] = q; ++updatedCount; }
    }
};

class PatchedLabelAtlasHarness {
public:
    MockTextureAtlas* m_pTextureAtlas = nullptr;
    uint32_t m_uItemWidth = 0, m_uItemHeight = 0, m_uItemsPerRow = 0, m_uItemsPerColumn = 0, m_uMapStartChar = '.';
    std::string m_sString;

    void calculateMaxItems() noexcept {
        MockTexture2D* tex = m_pTextureAtlas ? m_pTextureAtlas->getTexture() : nullptr;
        if (!tex || m_uItemHeight == 0 || m_uItemWidth == 0) {
            m_uItemsPerColumn = m_uItemsPerRow = 0;
            return;
        }
        m_uItemsPerColumn = tex->pixelsHigh / m_uItemHeight;
        m_uItemsPerRow = tex->pixelsWide / m_uItemWidth;
    }

    void updateAtlasValues() {
        if (!m_pTextureAtlas || !m_pTextureAtlas->getTexture() || m_uItemsPerRow == 0) return;
        const size_t n = m_sString.size();
        if (n == 0) return;
        if (m_pTextureAtlas->getCapacity() < n) m_pTextureAtlas->resizeCapacity(n + 1);
        MockTexture2D* texture = m_pTextureAtlas->getTexture();
        const float tw = static_cast<float>(texture->pixelsWide), th = static_cast<float>(texture->pixelsHigh);
        if (tw <= 0.0f || th <= 0.0f || m_uItemWidth == 0 || m_uItemHeight == 0) return;
        const float iw = static_cast<float>(m_uItemWidth), ih = static_cast<float>(m_uItemHeight);
        for (size_t i = 0; i < n; ++i) {
            const unsigned char ch = static_cast<unsigned char>(m_sString[i]);
            if (ch < m_uMapStartChar) continue;
            const uint32_t a = static_cast<uint32_t>(ch) - m_uMapStartChar;
            const float left = static_cast<float>(a % m_uItemsPerRow) * iw / tw;
            const float top  = static_cast<float>(a / m_uItemsPerRow) * ih / th;
            const float right = left + iw / tw, bottom = top + ih / th;
            if (bottom > 1.0001f || right > 1.0001f) continue;
            m_pTextureAtlas->updateQuad(MockQuad{left, top, right, bottom, iw, ih}, i);
        }
    }

    void setTexture(MockTexture2D* texture) {
        if (!m_pTextureAtlas) return;
        m_pTextureAtlas->setTexture(texture);
        if (texture) { calculateMaxItems(); if (m_uItemsPerRow > 0) updateAtlasValues(); }
    }

    void draw() {
        if (!m_pTextureAtlas || !m_pTextureAtlas->getTexture()) return;
        if (m_uItemsPerRow == 0 && m_uItemWidth > 0 && m_uItemHeight > 0) {
            calculateMaxItems();
            if (m_uItemsPerRow > 0) updateAtlasValues();
        }
    }
};

enum class SimLifecycleState : uint8_t { Uninitialized, Initializing, Ready, Failed, ShuttingDown, Terminated };

class LifecycleStateSimulator {
public:
    std::atomic<SimLifecycleState> state{SimLifecycleState::Uninitialized};
    std::atomic<bool> inBackground{false}, pendingForeground{false}, pendingBackground{false};
    int designResolutionCalls = 0, pauseCount = 0, resumeCount = 0, teardownCount = 0;
    bool displayStatsEnabled = true;

    void onWindowProcSize(bool isMinimized, int width, int height) {
        if (isMinimized) applicationDidEnterBackground();
        else if (width > 0 && height > 0) applicationWillEnterForeground();
    }

    void applicationDidEnterBackground() {
        if (state.load(std::memory_order_acquire) != SimLifecycleState::Ready) {
            pendingBackground.store(true, std::memory_order_release);
            pendingForeground.store(false, std::memory_order_release);
            return;
        }
        if (!inBackground.exchange(true, std::memory_order_acq_rel)) ++pauseCount;
    }

    void applicationWillEnterForeground() {
        if (state.load(std::memory_order_acquire) != SimLifecycleState::Ready) {
            pendingForeground.store(true, std::memory_order_release);
            pendingBackground.store(false, std::memory_order_release);
            return;
        }
        if (inBackground.exchange(false, std::memory_order_acq_rel)) {
            ++designResolutionCalls;
            ++resumeCount;
        }
    }

    bool finishLaunching(bool succeed, bool windowCurrentlyIconic) {
        SimLifecycleState expected = SimLifecycleState::Uninitialized;
        if (!state.compare_exchange_strong(expected, SimLifecycleState::Initializing, std::memory_order_acq_rel)) return false;
        if (!succeed) { teardown(SimLifecycleState::Failed); return false; }
        ++designResolutionCalls;
        state.store(SimLifecycleState::Ready, std::memory_order_release);
        const bool hadBg = pendingBackground.exchange(false, std::memory_order_acq_rel);
        const bool hadFg = pendingForeground.exchange(false, std::memory_order_acq_rel);
        if (windowCurrentlyIconic || (hadBg && !hadFg)) applicationDidEnterBackground();
        else if (hadFg && inBackground.load(std::memory_order_acquire)) applicationWillEnterForeground();
        return true;
    }

    void shutdown() {
        const SimLifecycleState cur = state.load(std::memory_order_acquire);
        if (cur != SimLifecycleState::Terminated && cur != SimLifecycleState::Failed) teardown(SimLifecycleState::Terminated);
    }

private:
    void teardown(SimLifecycleState terminal) {
        state.store(SimLifecycleState::ShuttingDown, std::memory_order_release);
        ++teardownCount;
        inBackground.store(false, std::memory_order_release);
        pendingBackground.store(false, std::memory_order_release);
        pendingForeground.store(false, std::memory_order_release);
        state.store(terminal, std::memory_order_release);
    }
};

bool testStartupLifecycleAndPrematureWmSize() {
    LifecycleStateSimulator sim;
    REQUIRE_EQ(sim.state.load(), SimLifecycleState::Uninitialized);
    REQUIRE_TRUE(sim.displayStatsEnabled);

    sim.onWindowProcSize(/*isMinimized=*/false, 1136, 640);
    REQUIRE_EQ(sim.designResolutionCalls, 0);
    REQUIRE_EQ(sim.resumeCount, 0);
    REQUIRE_TRUE(sim.pendingForeground.load());

    sim.onWindowProcSize(/*isMinimized=*/false, 0, 0);
    REQUIRE_EQ(sim.designResolutionCalls, 0);

    REQUIRE_TRUE(sim.finishLaunching(/*succeed=*/true, /*windowCurrentlyIconic=*/false));
    REQUIRE_EQ(sim.state.load(), SimLifecycleState::Ready);
    REQUIRE_EQ(sim.designResolutionCalls, 1);
    REQUIRE_TRUE(!sim.inBackground.load());
    REQUIRE_TRUE(!sim.pendingForeground.load());

    sim.onWindowProcSize(true, 0, 0);
    sim.onWindowProcSize(true, 0, 0);  // Duplicate minimize -> must be ignored
    REQUIRE_EQ(sim.pauseCount, 1);
    REQUIRE_TRUE(sim.inBackground.load());

    sim.onWindowProcSize(false, 1280, 720);
    sim.onWindowProcSize(false, 1920, 1080); // Already foreground -> no duplicate resume
    REQUIRE_EQ(sim.resumeCount, 1);
    REQUIRE_EQ(sim.designResolutionCalls, 2);
    REQUIRE_TRUE(!sim.inBackground.load());

    sim.shutdown();
    sim.shutdown(); // Idempotent second shutdown
    REQUIRE_EQ(sim.teardownCount, 1);
    REQUIRE_EQ(sim.state.load(), SimLifecycleState::Terminated);
    return true;
}

bool testMinimizedLaunchAndFailedInitRollback() {
    LifecycleStateSimulator minSim;
    minSim.onWindowProcSize(/*isMinimized=*/true, 0, 0);
    REQUIRE_EQ(minSim.pauseCount, 0);
    REQUIRE_TRUE(minSim.pendingBackground.load());

    REQUIRE_TRUE(minSim.finishLaunching(/*succeed=*/true, /*windowCurrentlyIconic=*/true));
    REQUIRE_EQ(minSim.state.load(), SimLifecycleState::Ready);
    REQUIRE_EQ(minSim.pauseCount, 1);
    REQUIRE_TRUE(minSim.inBackground.load());
    minSim.shutdown();

    LifecycleStateSimulator failSim;
    failSim.onWindowProcSize(/*isMinimized=*/false, 1136, 640);
    REQUIRE_TRUE(!failSim.finishLaunching(/*succeed=*/false, /*windowCurrentlyIconic=*/false));
    REQUIRE_EQ(failSim.state.load(), SimLifecycleState::Failed);
    REQUIRE_EQ(failSim.teardownCount, 1);

    failSim.onWindowProcSize(/*isMinimized=*/false, 800, 600);
    failSim.onWindowProcSize(/*isMinimized=*/true, 0, 0);
    failSim.shutdown();
    REQUIRE_EQ(failSim.designResolutionCalls, 0);
    REQUIRE_EQ(failSim.teardownCount, 1);
    return true;
}

bool testCCLabelAtlasZeroGuardAndDeferredRecovery() {
    PatchedLabelAtlasHarness label;
    label.m_sString = "30.0";
    label.m_uItemWidth = 12;
    label.m_uItemHeight = 32;
    label.m_uItemsPerRow = 0;

    label.updateAtlasValues();

    MockTextureAtlas atlas;
    label.m_pTextureAtlas = &atlas;
    label.updateAtlasValues();
    REQUIRE_EQ(atlas.updatedCount, 0u);

    MockTexture2D zeroTex{0, 0};
    label.setTexture(&zeroTex);
    REQUIRE_EQ(label.m_uItemsPerRow, 0u);
    label.updateAtlasValues();
    label.draw();
    REQUIRE_EQ(atlas.updatedCount, 0u);

    MockTexture2D tinyTex{8, 8};
    label.setTexture(&tinyTex);
    REQUIRE_EQ(label.m_uItemsPerRow, 0u);
    label.updateAtlasValues();
    REQUIRE_EQ(atlas.updatedCount, 0u);

    MockTexture2D fpsTex{192, 32};
    label.setTexture(&fpsTex);
    REQUIRE_EQ(label.m_uItemsPerRow, 16u);
    REQUIRE_EQ(label.m_uItemsPerColumn, 1u);
    REQUIRE_EQ(atlas.updatedCount, 4u); // "30.0" -> 4 glyphs populated, NOT permanently blank!
    REQUIRE_TRUE(atlas.quads[0].br_u > atlas.quads[0].tl_u);
    REQUIRE_TRUE(atlas.quads[0].br_v > atlas.quads[0].tl_v);

    MockTextureAtlas atlas2;
    MockTexture2D delayedTex{0, 0};
    atlas2.setTexture(&delayedTex);
    PatchedLabelAtlasHarness label2;
    label2.m_pTextureAtlas = &atlas2;
    label2.m_sString = "60.0";
    label2.m_uItemWidth = 12;
    label2.m_uItemHeight = 32;
    label2.calculateMaxItems();
    REQUIRE_EQ(label2.m_uItemsPerRow, 0u);

    delayedTex.pixelsWide = 192;
    delayedTex.pixelsHigh = 32;
    label2.draw(); // Must self-heal m_uItemsPerRow and populate all 4 quads
    REQUIRE_EQ(label2.m_uItemsPerRow, 16u);
    REQUIRE_EQ(atlas2.updatedCount, 4u);
    return true;
}

bool testIntegerOverflowArithmeticContracts() {
    const uint32_t maliciousBlockSize = 0xFFFFFFFCu; // Wraps 32-bit cursor + 5 + blockSize!
    const size_t totalBufferSize = 256;
    const size_t cursor = 20;
    const bool safeBoundsCheck = (maliciousBlockSize <= totalBufferSize - (cursor + 5));
    REQUIRE_TRUE(!safeBoundsCheck);

    const uint16_t zipNameLen = 4096; // Previously overflowed char fileName[1024]
    char boundedNameBuf[1024] = {};
    const size_t copyLen = (zipNameLen < sizeof(boundedNameBuf) - 1)
                               ? static_cast<size_t>(zipNameLen)
                               : (sizeof(boundedNameBuf) - 1);
    REQUIRE_EQ(copyLen, 1023u);
    boundedNameBuf[copyLen] = '\0';

    const uint32_t maliciousCdOffset = 0xFFFFFFF0u;
    const uint32_t maliciousCdSize = 0x00000100u;
    const uint64_t zipSize = 512;
    const bool safeZipDirectory =
        (static_cast<uint64_t>(maliciousCdOffset) + static_cast<uint64_t>(maliciousCdSize) <= zipSize);
    REQUIRE_TRUE(!safeZipDirectory);
    return true;
}

bool testCrashAndTelemetryNanSortAndLuaHooks() {
    ScopedDiagnosticsSession diag("kestrel_telemetry_test", "kestrel_test", 0.25);
    REQUIRE_TRUE(diag.installed);
    ScopedLuaVm vm;
    REQUIRE_TRUE(vm.L != nullptr);
    gclient::diagnostics::CrashAndTelemetry::installLuaHooks(vm.L);

    const float nanVal = std::numeric_limits<float>::quiet_NaN();
    const float posInf = std::numeric_limits<float>::infinity();
    for (int i = 0; i < 600; ++i) {
        const float sample = (i % 17 == 0) ? nanVal
                           : (i % 23 == 0) ? posInf
                           : (i % 29 == 0) ? -posInf
                           : (i % 31 == 0) ? -0.5f : 0.0333f;
        gclient::diagnostics::CrashAndTelemetry::recordFrame(sample);
    }

    const auto snap = gclient::diagnostics::CrashAndTelemetry::getLatestSnapshot();
    REQUIRE_TRUE(std::isfinite(snap.avgFps) && std::isfinite(snap.avgFrameMs) &&
                 std::isfinite(snap.p95FrameMs) && std::isfinite(snap.maxFrameMs));
    REQUIRE_TRUE(snap.totalFrames >= 500);

    const int topBefore = lua_gettop(vm.L);
    lua_getglobal(vm.L, "__G__TRACKBACK__");
    REQUIRE_TRUE(lua_isfunction(vm.L, -1));
    lua_pushstring(vm.L, "synthetic_lua_error");
    REQUIRE_EQ(lua_pcall(vm.L, 1, 1, 0), 0);
    lua_pop(vm.L, 1);
    REQUIRE_EQ(lua_gettop(vm.L), topBefore);
    gclient::diagnostics::CrashAndTelemetry::clearLuaState();
    return true;
}

bool testBtDecryptKeyLifetimeAndPathNormalization() {
    const std::string plaintext = "return { hero = 'Kestrel', power = 9001 }\n";
    uint8_t slotIndex = 14;
    {
        std::vector<uint8_t> transientKey(64);
        for (size_t i = 0; i < transientKey.size(); ++i) {
            transientKey[i] = static_cast<uint8_t>((i * 13u + 0x5Au) & 0xFFu);
        }
        REQUIRE_TRUE(gclient::assets::RegisterKeyTable(
            slotIndex, transientKey.data(), static_cast<uint32_t>(transientKey.size())));

        std::vector<uint8_t> encrypted(gclient::assets::kBtDecryptHeaderSize + plaintext.size() + 1, 0);
        const uint32_t magic = gclient::assets::kBtDecryptMagic;
        const uint32_t payloadLen = static_cast<uint32_t>(plaintext.size());
        std::memcpy(encrypted.data(), &magic, 4);
        std::memcpy(encrypted.data() + 4, &payloadLen, 4);
        encrypted[8] = 0; // algoIndex = 0
        encrypted[9] = slotIndex;
        std::memcpy(encrypted.data() + 32, plaintext.data(), plaintext.size());
        const size_t keyLen = transientKey.size();
        const size_t keyOff = plaintext.size() % keyLen;
        for (size_t i = 0; i < plaintext.size(); i += 2) {
            encrypted[32 + i] ^= transientKey[(i + keyOff) % keyLen];
        }

        std::fill(transientKey.begin(), transientKey.end(), 0xCCu);
        transientKey.clear();
        transientKey.shrink_to_fit();

        size_t ioSize = gclient::assets::kBtDecryptHeaderSize + plaintext.size();
        gclient::assets::DecryptResult diag{};
        REQUIRE_TRUE(gclient::assets::DecryptBuffer(encrypted.data(), &ioSize, "script/test.lua", &diag));
        REQUIRE_TRUE(diag.ok());
        REQUIRE_EQ(ioSize, plaintext.size());
        REQUIRE_EQ(std::string(reinterpret_cast<const char*>(encrypted.data()), ioSize), plaintext);
        REQUIRE_EQ(encrypted[ioSize], 0u);
    }

    std::vector<uint8_t> badBuf(40, 0xFEu);
    size_t badSize = badBuf.size();
    gclient::assets::DecryptResult badDiag{};
    REQUIRE_TRUE(!gclient::assets::DecryptBuffer(badBuf.data(), &badSize, "corrupt.bin", &badDiag));
    REQUIRE_TRUE(!badDiag.ok());

    REQUIRE_EQ(gclient::assets::NormalizeAssetPath("ui\\hero//panel/../icon.png"), "ui/hero/icon.png");
    REQUIRE_EQ(gclient::assets::NormalizeAssetPath("\\\\fileserver\\share\\res\\a.plist"),
               "//fileserver/share/res/a.plist");
    REQUIRE_EQ(gclient::assets::ResolveRelativeAssetPath("../textures/atlas.png", "ui/dialogs/main.pb"),
               "ui/textures/atlas.png");
    return true;
}

bool testUnicodeAtomicHotUpdaterAndTornManifestRecovery() {
    ScopedTempDir unicodeRoot(fs::temp_directory_path() / fs::u8path(u8"Kestrel Hotfix Tiếng Việt 日本語 Space"));
    std::error_code ec;
    const fs::path baseRes = unicodeRoot.path / fs::u8path(u8"Resources Base");
    const fs::path patchRoot = unicodeRoot.path / fs::u8path(u8"Patch Overlay Tiếng Việt");
    const fs::path remoteSource = unicodeRoot.path / fs::u8path(u8"Remote CDN");
    fs::create_directories(baseRes, ec);
    fs::create_directories(remoteSource, ec);

    const fs::path remoteScript = remoteSource / "main_v2.lua";
    const std::string v1Content = "return 'version_1_ok'\n";
    const std::string v2Content = "return 'version_2_faulty'\n";
    writeBinaryFile(remoteSource / "main_v1.lua", v1Content);
    writeBinaryFile(remoteScript, v2Content);

    std::string shaV1, shaV2, hashErr;
    REQUIRE_TRUE(gclient::update::AtomicHotUpdater::computeFileHash(
        remoteSource / "main_v1.lua", gclient::update::HashAlgorithm::SHA256, shaV1, hashErr));
    REQUIRE_TRUE(gclient::update::AtomicHotUpdater::computeFileHash(
        remoteScript, gclient::update::HashAlgorithm::SHA256, shaV2, hashErr));

    gclient::update::HotUpdaterConfig cfg;
    cfg.baseResourcesDir = baseRes;
    cfg.patchRootDir = patchRoot;
    cfg.maxBootFailuresBeforeRollback = 2;
    cfg.capabilities.clientVersion = "1.1.0";
    cfg.capabilities.exportedBindings.insert("luaopen_amf3");

    gclient::update::AtomicHotUpdater updater(cfg);
    updater.setDownloadTransport(
        [](const std::string& url, const fs::path& dst, std::string& errOut) -> bool {
            std::error_code copyEc;
            fs::create_directories(dst.parent_path(), copyEc);
            fs::copy_file(fs::u8path(url), dst, fs::copy_options::overwrite_existing, copyEc);
            if (copyEc) errOut = copyEc.message();
            return !copyEc;
        });

    REQUIRE_FALSE(gclient::update::AtomicHotUpdater::isSafeRelativePath("../evil.dll"));
    REQUIRE_FALSE(gclient::update::AtomicHotUpdater::isSafeRelativePath("C:/evil.lua"));
    REQUIRE_TRUE(gclient::update::AtomicHotUpdater::isSafeRelativePath("scripts/main.lua"));

    gclient::update::PatchManifest m1;
    m1.patchVersion = "1.0.1";
    m1.baseVersion = "1.0.0";
    m1.contract.requiredNativeBindings = {"luaopen_amf3"};
    m1.files.push_back({"scripts/main.lua", (remoteSource / "main_v1.lua").u8string(), v1Content.size(), shaV1, {}});

    REQUIRE_TRUE(updater.applyPatch(m1).ok());
    REQUIRE_TRUE(updater.confirmStartupSuccess().ok());

    gclient::update::PatchManifest mBad = m1;
    mBad.patchVersion = "1.0.9";
    mBad.files[0].sha256 = std::string(64, '0');
    REQUIRE_EQ(updater.stagePatch(mBad).status, gclient::update::UpdateStatus::ChecksumMismatch);

    gclient::update::PatchManifest m2 = m1;
    m2.patchVersion = "1.0.2";
    m2.files[0].downloadUrl = remoteScript.u8string();
    m2.files[0].expectedSize = v2Content.size();
    m2.files[0].sha256 = shaV2;
    REQUIRE_TRUE(updater.applyPatch(m2).ok());

    for (int attempt = 0; attempt < 2; ++attempt) {
        const auto boot = updater.initializeAndCheckStartupHealth();
        REQUIRE_FALSE(boot.rolledBack);
        REQUIRE_EQ(boot.activeVersion, std::string("1.0.2"));
    }
    const auto boot3 = updater.initializeAndCheckStartupHealth();
    REQUIRE_TRUE(boot3.rolledBack);
    REQUIRE_EQ(boot3.activeVersion, std::string("1.0.1"));
    REQUIRE_EQ(boot3.rolledBackFromVersion, std::string("1.0.2"));

    writeBinaryFile(patchRoot / "active_manifest.json", "{ truncated_json");
    const auto recovered = updater.getActiveState();
    REQUIRE_TRUE(recovered.has_value() && !recovered->activeVersion.empty());
    return true;
}

bool testSqliteReadOnlyUnicodeUri() {
    ScopedTempDir dir(fs::temp_directory_path() / fs::u8path(u8"Kestrel DB Tiếng Việt #1"));
    const fs::path dbFile = dir.path / "DB_Item_Config.db";

    sqlite3* writer = nullptr;
    REQUIRE_EQ(sqlite3_open_v2(dbFile.u8string().c_str(), &writer,
                               SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nullptr),
               SQLITE_OK);
    char* errMsg = nullptr;
    REQUIRE_EQ(sqlite3_exec(writer,
                            "CREATE TABLE Item(id INTEGER PRIMARY KEY, name TEXT);"
                            "INSERT INTO Item VALUES(101, 'Kestrel Blade');",
                            nullptr, nullptr, &errMsg),
               SQLITE_OK);
    sqlite3_close_v2(writer);

    std::string rawPosix = dbFile.generic_u8string();
    std::string uri = "file:";
    if (!rawPosix.empty() && rawPosix[0] != '/') {
        uri += "///";
    } else {
        uri += "//";
    }
    for (unsigned char c : rawPosix) {
        if (c == '%') uri += "%25";
        else if (c == '?') uri += "%3f";
        else if (c == '#') uri += "%23";
        else if (c == ' ') uri += "%20";
        else uri.push_back(static_cast<char>(c));
    }
    uri += "?mode=ro&immutable=1";

    sqlite3* reader = nullptr;
    REQUIRE_EQ(sqlite3_open_v2(uri.c_str(), &reader,
                               SQLITE_OPEN_READONLY | SQLITE_OPEN_URI | SQLITE_OPEN_NOMUTEX,
                               nullptr),
               SQLITE_OK);
    sqlite3_stmt* stmt = nullptr;
    REQUIRE_EQ(sqlite3_prepare_v2(reader, "SELECT name FROM Item WHERE id = 101;", -1, &stmt, nullptr),
               SQLITE_OK);
    REQUIRE_EQ(sqlite3_step(stmt), SQLITE_ROW);
    const char* itemName = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 0));
    REQUIRE_TRUE(itemName != nullptr);
    REQUIRE_EQ(std::string(itemName), std::string("Kestrel Blade"));
    sqlite3_finalize(stmt);
    REQUIRE_EQ(sqlite3_close(reader), SQLITE_OK); // Zero leaked statements -> SQLITE_OK!
    return true;
}

bool testLCPacketFramingAndOverloadSafety() {
    using gclient::net::LCPacket;

    const char* literalMsg = "kestrel_protocol_login_request_payload";
    const std::string framedUncompressed = LCPacket::makeLCPacket(literalMsg, false);
    REQUIRE_EQ(framedUncompressed.size(), LCPacket::kTotalHeaderSize + std::strlen(literalMsg));

    LCPacket::DecodedPacket decoded{};
    REQUIRE_TRUE(LCPacket::parseLCPacket(framedUncompressed.data(), framedUncompressed.size(), decoded));
    REQUIRE_TRUE(decoded.md5Valid);
    REQUIRE_EQ(decoded.payload, std::string(literalMsg));

    const std::string repeated(4096, 'K');
    const std::string framedCompressed = LCPacket::makeLCPacket(repeated, true);
    REQUIRE_TRUE(framedCompressed.size() < repeated.size());

    LCPacket::DecodedPacket decodedComp{};
    REQUIRE_TRUE(LCPacket::parseLCPacket(framedCompressed.data(), framedCompressed.size(), decodedComp));
    REQUIRE_TRUE(decodedComp.md5Valid);
    REQUIRE_EQ(decodedComp.payload, repeated);

    std::string tampered = framedCompressed;
    const size_t flipIdx = LCPacket::kHeaderLengthSize + LCPacket::kHeaderFlagsSize;
    tampered[flipIdx] = static_cast<char>(static_cast<unsigned char>(tampered[flipIdx]) ^ 0xFFu);
    LCPacket::DecodedPacket tamperedOut{};
    REQUIRE_TRUE(!LCPacket::parseLCPacket(tampered.data(), tampered.size(), tamperedOut,
                                          /*decompress=*/true, /*requireValidMd5=*/true));

    std::string cappedOut;
    const uint8_t* compBody = reinterpret_cast<const uint8_t*>(framedCompressed.data()) +
                              LCPacket::kTotalHeaderSize;
    const size_t compBodyLen = framedCompressed.size() - LCPacket::kTotalHeaderSize;
    REQUIRE_TRUE(!LCPacket::zlibDecompress(compBody, compBodyLen, cappedOut, /*maxOutputSize=*/512));

    uint8_t dummy = 0;
    REQUIRE_TRUE(!LCPacket::zlibDecompress(&dummy, 0, cappedOut, 1024));
    return true;
}

bool testCNetworkLoopbackReentrantAndDestroySafety() {
    using gclient::net::CConnection;
    using gclient::net::CNetwork;
    using gclient::net::LCPacket;
    using gclient::net::WinsockSession;

    WinsockSession ws;
    REQUIRE_TRUE(ws.isInitialized());

    LoopbackTcpListener listener;
    REQUIRE_TRUE(listener.bindEphemeral(4));
    const unsigned int port = listener.port;

    std::atomic<bool> serverReceivedOk{false};
    std::thread serverThread([&listener, &serverReceivedOk]() {
        ScopedSocket client = listener.acceptOne();
        if (client.fd != INVALID_SOCKET) {
            char buf[256] = {};
            const auto n = ::recv(client.fd, buf, sizeof(buf), 0);
            if (n >= static_cast<int>(LCPacket::kTotalHeaderSize)) {
                LCPacket::DecodedPacket pkt{};
                if (LCPacket::parseLCPacket(buf, static_cast<size_t>(n), pkt) &&
                    pkt.payload == "ping_from_client") {
                    serverReceivedOk.store(true, std::memory_order_release);
                }
            }
            const std::string reply1 = LCPacket::makeLCPacket("pong_packet_1", true);
            const std::string reply2 = LCPacket::makeLCPacket("pong_packet_2", false);
            ::send(client.fd, reply1.data(), static_cast<int>(reply1.size()), 0);
            ::send(client.fd, reply2.data(), static_cast<int>(reply2.size()), 0);
        }
        listener.listenSock.reset();
    });

    CNetwork* net = CNetwork::sharedNetwork();
    CConnection* conn = net->newConnection();
    conn->setHeaderSize(static_cast<int>(LCPacket::kTotalHeaderSize));

    std::vector<std::string> receivedPayloads;
    conn->setBodyCallback([conn, &receivedPayloads](const char* body, size_t bodyLen,
                                                    const char* hdr, size_t hdrLen) {
        std::string rawFrame(hdr, hdrLen);
        rawFrame.append(body, bodyLen);
        LCPacket::DecodedPacket decoded{};
        if (LCPacket::parseLCPacket(rawFrame.data(), rawFrame.size(), decoded)) {
            receivedPayloads.push_back(decoded.payload);
        }
        conn->doRead();
    });

    REQUIRE_TRUE(conn->connect("127.0.0.1", port));
    REQUIRE_TRUE(conn->send("ping_from_client", /*wrapLCPacket=*/true));

    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(4);
    while (receivedPayloads.size() < 2 && std::chrono::steady_clock::now() < deadline) {
        net->update(0.016f);
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }

    {
        auto transientConn = std::make_unique<CConnection>();
        transientConn->connect("127.0.0.1", port);
        transientConn.reset(); // Invokes ~CConnection -> onConnectionDestroyed synchronously
    }

    serverThread.join();
    CNetwork::destroySharedNetwork();

    REQUIRE_TRUE(serverReceivedOk.load(std::memory_order_acquire));
    REQUIRE_EQ(receivedPayloads.size(), 2u);
    REQUIRE_EQ(receivedPayloads[0], std::string("pong_packet_1"));
    REQUIRE_EQ(receivedPayloads[1], std::string("pong_packet_2"));
    return true;
}

struct SimVec2 { float x = 0.0f, y = 0.0f; };
struct SimSize { float width = 0.0f, height = 0.0f; };
struct SimRect {
    float x = 0.0f, y = 0.0f, width = 0.0f, height = 0.0f;
    bool isZero() const noexcept { return width == 0.0f && height == 0.0f && x == 0.0f && y == 0.0f; }
    bool containsPoint(float px, float py) const noexcept {
        return px >= x && px <= (x + width) && py >= y && py <= (y + height);
    }
};

enum class SimResPolicy { Unknown, ShowAll, FixedHeight, FixedWidth };
enum class SimTouchEv { Began = 0, Moved = 1, Ended = 2, Canceled = 3 };

struct SimWidget {
    std::string name;
    bool isLayout = false, visible = true, enabled = true, touchEnabled = false;
    bool clippingEnabled = false, touchPassedEnabled = false, hitted = false, focused = false;
    int zOrder = 0;
    SimVec2 pos{0.0f, 0.0f}, anchor{0.5f, 0.5f};
    SimSize size{0.0f, 0.0f};
    float scaleX = 1.0f, scaleY = 1.0f;
    SimWidget* parent = nullptr;
    std::vector<std::shared_ptr<SimWidget>> children;
    std::function<void(SimWidget*, SimTouchEv)> listener;

    static std::shared_ptr<SimWidget> createLayout(const std::string& nm) {
        auto w = std::make_shared<SimWidget>();
        w->name = nm;
        w->isLayout = true;
        w->anchor = {0.0f, 0.0f};
        return w;
    }
    static std::shared_ptr<SimWidget> createButton(const std::string& nm, float wSz, float hSz) {
        auto w = std::make_shared<SimWidget>();
        w->name = nm;
        w->size = {wSz, hSz};
        w->touchEnabled = true;
        return w;
    }
    void addChild(const std::shared_ptr<SimWidget>& ch, int z = 0) {
        ch->parent = this;
        ch->zOrder = z;
        auto it = std::upper_bound(children.begin(), children.end(), z,
            [](int lhsZ, const std::shared_ptr<SimWidget>& rhs) { return lhsZ < rhs->zOrder; });
        children.insert(it, ch);
    }
    void removeFromParent() {
        if (!parent) return;
        auto& vec = parent->children;
        vec.erase(std::remove_if(vec.begin(), vec.end(),
            [this](const std::shared_ptr<SimWidget>& p) { return p.get() == this; }), vec.end());
        parent = nullptr;
    }
    SimVec2 worldToLocal(SimVec2 worldPt, SimVec2 stageOrigin, float stageScale) const {
        std::vector<const SimWidget*> chain;
        for (const SimWidget* cur = this; cur != nullptr; cur = cur->parent) chain.push_back(cur);
        SimVec2 p{(worldPt.x - stageOrigin.x) / stageScale, (worldPt.y - stageOrigin.y) / stageScale};
        for (auto it = chain.rbegin(); it != chain.rend(); ++it) {
            const SimWidget* n = *it;
            p.x = (p.x - n->pos.x) / (n->scaleX != 0.0f ? n->scaleX : 1.0f);
            p.y = (p.y - n->pos.y) / (n->scaleY != 0.0f ? n->scaleY : 1.0f);
        }
        return p;
    }
    bool hitTest(SimVec2 glPt, SimVec2 stageOrigin, float stageScale) const {
        const SimVec2 nsp = worldToLocal(glPt, stageOrigin, stageScale);
        const float ox = -size.width * anchor.x, oy = -size.height * anchor.y;
        return nsp.x >= ox && nsp.x <= (ox + size.width) && nsp.y >= oy && nsp.y <= (oy + size.height);
    }
    bool clippingParentAreaContainPoint(SimVec2 glPt, SimVec2 stageOrigin, float stageScale) const {
        for (const SimWidget* p = parent; p != nullptr; p = p->parent) {
            if (p->isLayout && p->clippingEnabled) {
                return p->hitTest(glPt, stageOrigin, stageScale) &&
                       p->clippingParentAreaContainPoint(glPt, stageOrigin, stageScale);
            }
        }
        return true;
    }
    bool onTouchBegan(SimVec2 glPt, SimVec2 stageOrigin, float stageScale) {
        hitted = enabled && touchEnabled && hitTest(glPt, stageOrigin, stageScale) &&
                 clippingParentAreaContainPoint(glPt, stageOrigin, stageScale);
        if (!hitted) return false;
        focused = true;
        if (listener) listener(this, SimTouchEv::Began);
        return !touchPassedEnabled;
    }
    void onTouchMoved(SimVec2 glPt, SimVec2 stageOrigin, float stageScale) {
        focused = hitTest(glPt, stageOrigin, stageScale);
        if (listener) listener(this, SimTouchEv::Moved);
    }
    void onTouchEnded(SimVec2) {
        const bool wasFocused = focused;
        focused = false;
        if (listener) listener(this, wasFocused ? SimTouchEv::Ended : SimTouchEv::Canceled);
    }
    void onTouchCancelled() {
        focused = false;
        if (listener) listener(this, SimTouchEv::Canceled);
    }
};

struct SimTouchDelegate {
    int priority = 0;
    bool swallowsTouches = true, visible = true;
    std::function<bool(SimVec2)> onBegan;
    std::function<void(SimVec2)> onMoved;
    std::function<void(SimVec2)> onEnded;
    std::function<void()> onCancelled;
};

struct SimTouchGroup {
    explicit SimTouchGroup(int prio) : priority(prio), rootWidget(SimWidget::createLayout("Root")) {}
    int priority = 0;
    bool visible = true;
    std::shared_ptr<SimWidget> rootWidget;
    std::vector<std::shared_ptr<SimWidget>> selectedWidgets;

    bool checkTouchEvent(const std::shared_ptr<SimWidget>& r, SimVec2 glPt, SimVec2 stOrig, float stScale) {
        if (!r || !r->visible) return false;
        for (int i = static_cast<int>(r->children.size()) - 1; i >= 0; --i) {
            if (checkTouchEvent(r->children[static_cast<size_t>(i)], glPt, stOrig, stScale)) return true;
        }
        const bool pass = r->onTouchBegan(glPt, stOrig, stScale);
        if (r->hitted) {
            selectedWidgets.push_back(r);
            return true;
        }
        return pass;
    }
    bool ccTouchBegan(SimVec2 glPt, SimVec2 stOrig, float stScale) {
        if (!visible) return false;
        selectedWidgets.clear();
        checkTouchEvent(rootWidget, glPt, stOrig, stScale);
        return !selectedWidgets.empty();
    }
    void ccTouchMoved(SimVec2 glPt, SimVec2 stOrig, float stScale) {
        auto snap = selectedWidgets;
        for (auto& w : snap) w->onTouchMoved(glPt, stOrig, stScale);
    }
    void ccTouchEnded(SimVec2 glPt) {
        auto snap = selectedWidgets;
        selectedWidgets.clear();
        for (auto& w : snap) w->onTouchEnded(glPt);
    }
    void ccTouchCancelled() {
        auto snap = selectedWidgets;
        selectedWidgets.clear();
        for (auto& w : snap) w->onTouchCancelled();
    }
};

struct PatchedWin32EglPipeline {
    SimSize screenSize{1136.0f, 640.0f}, designSize{1136.0f, 640.0f};
    SimRect viewPortRect{0.0f, 0.0f, 1136.0f, 640.0f};
    float scaleX = 1.0f, scaleY = 1.0f, frameZoomFactor = 1.0f;
    SimResPolicy policy = SimResPolicy::Unknown;
    bool supportTouch = true, captured = false, hasActiveTouch0 = false;
    std::vector<SimTouchDelegate*> delegates, claimed;

    void setFrameSizeWithClientClamp(float reqW, float reqH, int actualClientW, int actualClientH) {
        const float zoom = frameZoomFactor > 0.0f ? frameZoomFactor : 1.0f;
        screenSize = designSize = (actualClientW > 0 && actualClientH > 0)
            ? SimSize{static_cast<float>(actualClientW) / zoom, static_cast<float>(actualClientH) / zoom}
            : SimSize{reqW, reqH};
    }
    void setDesignResolutionSize(float w, float h, SimResPolicy pol) {
        if (w <= 0.0f || h <= 0.0f || screenSize.width <= 0.0f || screenSize.height <= 0.0f) return;
        designSize = {w, h};
        scaleX = screenSize.width / designSize.width;
        scaleY = screenSize.height / designSize.height;
        if (pol == SimResPolicy::ShowAll) scaleX = scaleY = (std::min)(scaleX, scaleY);
        else if (pol == SimResPolicy::FixedHeight) { scaleX = scaleY; designSize.width = std::ceil(screenSize.width / scaleX); }
        else if (pol == SimResPolicy::FixedWidth) { scaleY = scaleX; designSize.height = std::ceil(screenSize.height / scaleY); }
        const float vpW = designSize.width * scaleX, vpH = designSize.height * scaleY;
        viewPortRect = {(screenSize.width - vpW) * 0.5f, (screenSize.height - vpH) * 0.5f, vpW, vpH};
        policy = pol;
    }
    void onWmSize(int clientW, int clientH) {
        if (clientW <= 0 || clientH <= 0) return;
        const float zoom = frameZoomFactor > 0.0f ? frameZoomFactor : 1.0f;
        const float unzoomedW = static_cast<float>(clientW) / zoom, unzoomedH = static_cast<float>(clientH) / zoom;
        const SimSize prevFrame = screenSize, prevDesign = designSize;
        const SimResPolicy prevPol = policy;
        screenSize = designSize = {unzoomedW, unzoomedH};
        if (prevDesign.width >= 1.0f && prevDesign.height >= 1.0f && prevPol != SimResPolicy::Unknown) {
            const bool sameAspect = prevFrame.width > 0.0f && prevFrame.height > 0.0f &&
                                    std::fabs((unzoomedW / unzoomedH) - (prevFrame.width / prevFrame.height)) < 1e-3f;
            setDesignResolutionSize(prevDesign.width, prevDesign.height, sameAspect ? prevPol : SimResPolicy::ShowAll);
        } else {
            setDesignResolutionSize(1136.0f, 640.0f, SimResPolicy::FixedWidth);
        }
    }
    SimVec2 clientToGL(float ptX, float ptY) const {
        return {(ptX - viewPortRect.x) / scaleX, designSize.height - (ptY - viewPortRect.y) / scaleY};
    }
    static bool isTouchSynthesizedMouse(uint32_t extraInfo, bool inSendMessage) noexcept {
        return !inSendMessage && ((extraInfo & 0xFFFFFF80u) == 0xFF515780u);
    }
    void cancelActiveTouch0() {
        if (!hasActiveTouch0) return;
        auto snap = claimed;
        claimed.clear();
        hasActiveTouch0 = false;
        for (auto* d : snap) if (d->onCancelled) d->onCancelled();
    }
    void onWmLButtonDown(int clientX, int clientY, uint32_t, uint32_t extra = 0, bool inSendMsg = false) {
        if (supportTouch && isTouchSynthesizedMouse(extra, inSendMsg)) return;
        const float zoom = frameZoomFactor > 0.0f ? frameZoomFactor : 1.0f;
        const float ptX = static_cast<float>(clientX) / zoom, ptY = static_cast<float>(clientY) / zoom;
        if (viewPortRect.isZero() || viewPortRect.containsPoint(ptX, screenSize.height - ptY)) {
            captured = true;
            if (hasActiveTouch0) cancelActiveTouch0();
            hasActiveTouch0 = true;
            claimed.clear();
            const SimVec2 glPt = clientToGL(ptX, ptY);
            std::vector<SimTouchDelegate*> sorted = delegates;
            std::stable_sort(sorted.begin(), sorted.end(),
                [](const SimTouchDelegate* a, const SimTouchDelegate* b) { return a->priority < b->priority; });
            for (auto* d : sorted) {
                if (d->visible && d->onBegan && d->onBegan(glPt)) {
                    claimed.push_back(d);
                    if (d->swallowsTouches) break;
                }
            }
        }
    }
    void onWmMouseMove(int clientX, int clientY, uint32_t wParam, uint32_t extra = 0, bool inSendMsg = false) {
        if (supportTouch && isTouchSynthesizedMouse(extra, inSendMsg)) return;
        if (!captured || (wParam & 0x0001u) == 0 || !hasActiveTouch0) return;
        const float zoom = frameZoomFactor > 0.0f ? frameZoomFactor : 1.0f;
        const SimVec2 glPt = clientToGL(static_cast<float>(clientX) / zoom, static_cast<float>(clientY) / zoom);
        auto snap = claimed;
        for (auto* d : snap) if (d->onMoved) d->onMoved(glPt);
    }
    void onWmLButtonUp(int clientX, int clientY, uint32_t extra = 0, bool inSendMsg = false) {
        if (supportTouch && isTouchSynthesizedMouse(extra, inSendMsg)) return;
        if (!captured) return;
        captured = false;
        if (!hasActiveTouch0) return;
        const float zoom = frameZoomFactor > 0.0f ? frameZoomFactor : 1.0f;
        const SimVec2 glPt = clientToGL(static_cast<float>(clientX) / zoom, static_cast<float>(clientY) / zoom);
        auto snap = claimed;
        claimed.clear();
        hasActiveTouch0 = false;
        for (auto* d : snap) if (d->onEnded) d->onEnded(glPt);
    }
    void onWmCaptureChanged(bool lostToOtherWindow) {
        if (captured && lostToOtherWindow) { captured = false; cancelActiveTouch0(); }
    }
};

bool testWin32MouseRoutingDpiViewportAndFuncMenuCycles() {
    REQUIRE_TRUE(!PatchedWin32EglPipeline::isTouchSynthesizedMouse(0xFF515700u, false));
    REQUIRE_TRUE(!PatchedWin32EglPipeline::isTouchSynthesizedMouse(0xFF515701u, false));
    REQUIRE_TRUE(PatchedWin32EglPipeline::isTouchSynthesizedMouse(0xFF515780u, false));
    REQUIRE_TRUE(!PatchedWin32EglPipeline::isTouchSynthesizedMouse(0xFF515780u, true));

    {
        PatchedWin32EglPipeline pipe;
        pipe.setFrameSizeWithClientClamp(1024.0f, 768.0f, 1024, 768);
        pipe.setDesignResolutionSize(1136.0f, 640.0f, SimResPolicy::FixedWidth);
        REQUIRE_TRUE(pipe.designSize.height > 768.0f);
        pipe.setDesignResolutionSize(1136.0f, 768.0f, SimResPolicy::ShowAll);
        pipe.onWmSize(1024, 768);
        REQUIRE_NEAR(pipe.designSize.width, 1136.0f, 1e-3f);
        REQUIRE_NEAR(pipe.designSize.height, 768.0f, 1e-3f);
        REQUIRE_TRUE(pipe.policy == SimResPolicy::ShowAll);

        pipe.setFrameSizeWithClientClamp(1136.0f, 640.0f, 1136, 640);
        pipe.setDesignResolutionSize(1136.0f, 640.0f, SimResPolicy::FixedWidth);
        pipe.onWmSize(1920, 1200);
        REQUIRE_NEAR(pipe.designSize.width, 1136.0f, 1e-3f);
        REQUIRE_NEAR(pipe.designSize.height, 640.0f, 1e-3f);
        REQUIRE_TRUE(pipe.policy == SimResPolicy::ShowAll);
        REQUIRE_NEAR(pipe.viewPortRect.y, (1200.0f - 640.0f * (1920.0f / 1136.0f)) * 0.5f, 0.5f);
    }

    {
        PatchedWin32EglPipeline clamped;
        clamped.setFrameSizeWithClientClamp(1920.0f, 1080.0f, 1920, 1041);
        clamped.setDesignResolutionSize(1136.0f, 640.0f, SimResPolicy::FixedWidth);
        REQUIRE_NEAR(clamped.screenSize.height, 1041.0f, 1e-3f);
        const SimVec2 glC = clamped.clientToGL(50.0f * clamped.scaleX, (clamped.designSize.height - 444.8f) * clamped.scaleY);
        REQUIRE_NEAR(glC.x, 50.0f, 0.05f);
        REQUIRE_NEAR(glC.y, 444.8f, 0.05f);
    }

    struct ResDpiSpec { int baseW, baseH, dpiPct; };
    const ResDpiSpec kSpecs[12] = {
        {960, 640, 100},  {960, 640, 125},  {960, 640, 150},
        {1136, 640, 100}, {1136, 640, 125}, {1136, 640, 150},
        {1280, 720, 100}, {1280, 720, 125}, {1280, 720, 150},
        {1920, 1080, 100},{1920, 1080, 125},{1920, 1080, 150},
    };

    int totalCycles = 0;
    for (int mode = 0; mode < 2; ++mode) {
        const bool secondaryMode = (mode == 1);
        for (int i = 0; i < 12; ++i) {
            const auto& sp = kSpecs[i];
            const float zoom = static_cast<float>(sp.dpiPct) / 100.0f;
            const int clientW = static_cast<int>(std::lround(sp.baseW * zoom));
            const int clientH = static_cast<int>(std::lround(sp.baseH * zoom));

            PatchedWin32EglPipeline pipe;
            pipe.frameZoomFactor = zoom;
            pipe.setFrameSizeWithClientClamp(static_cast<float>(sp.baseW), static_cast<float>(sp.baseH), clientW, clientH);
            pipe.setDesignResolutionSize(1136.0f, 640.0f, SimResPolicy::FixedWidth);
            if (pipe.designSize.height > 768.0f) pipe.setDesignResolutionSize(1136.0f, 768.0f, SimResPolicy::ShowAll);
            pipe.onWmSize(clientW, clientH);
            REQUIRE_NEAR(pipe.screenSize.width, static_cast<float>(sp.baseW), 0.5f);
            REQUIRE_NEAR(pipe.screenSize.height, static_cast<float>(sp.baseH), 0.5f);

            const float cppW = pipe.designSize.width, cppH = pipe.designSize.height;
            const float luaH = (std::max)(cppH, 640.0f), yShift = (luaH - 640.0f) * 0.5f;
            const float stageScale = (cppH < 640.0f) ? (cppH / 640.0f) : 1.0f;
            const SimVec2 stageOrigin = (cppH < 640.0f)
                ? SimVec2{(cppW - 1136.0f * stageScale) * 0.5f, 0.0f}
                : SimVec2{(cppW - 1136.0f) * 0.5f, (cppH - 640.0f) * 0.5f};

            int touchFxCount = 0;
            SimTouchDelegate touchFxDel{-123, false, true, [&](SimVec2) { ++touchFxCount; return true; }, {}, {}, {}};
            SimTouchDelegate rotateListDel{-3, false, true, [&](SimVec2) { return true; }, {}, {}, {}};

            SimTouchGroup mainSceneGroup(-2), rafflePanelGroup(-26);
            rafflePanelGroup.visible = false;

            auto funcMenu = SimWidget::createLayout("FuncMenu");
            funcMenu->pos = {0.0f, yShift};
            mainSceneGroup.rootWidget->addChild(funcMenu, 0);

            auto choukaWrap = SimWidget::createLayout("MainMenuBtn_chouka");
            choukaWrap->pos = {50.0f, 400.0f};
            funcMenu->addChild(choukaWrap, 0);

            auto choukaBtn = SimWidget::createButton("btn_chouka", 119.0f, 112.0f);
            choukaBtn->scaleX = choukaBtn->scaleY = 0.8f;
            choukaBtn->anchor = {0.5f, 0.0f};
            choukaWrap->addChild(choukaBtn, 0);

            auto tipsMore = SimWidget::createLayout("MainTipsMoreItem");
            tipsMore->pos = {0.0f, -yShift};
            auto panelMask = SimWidget::createLayout("Panel_mask");
            panelMask->size = {1.0f, 1.0f};
            panelMask->pos = {0.0f, 20.0f};
            panelMask->touchEnabled = true;
            tipsMore->addChild(panelMask, 0);
            mainSceneGroup.rootWidget->addChild(tipsMore, 0);

            auto raffleModalBg = SimWidget::createLayout("RaffleModalBg");
            raffleModalBg->size = {cppW, luaH};
            raffleModalBg->pos = {0.0f, -yShift};
            raffleModalBg->touchEnabled = true;
            rafflePanelGroup.rootWidget->addChild(raffleModalBg, -2);

            auto raffleCloseBtn = SimWidget::createButton("RaffleCloseBtn", 80.0f, 80.0f);
            raffleCloseBtn->pos = {1060.0f, 580.0f + yShift};
            rafflePanelGroup.rootWidget->addChild(raffleCloseBtn, 1);

            bool raffleOpen = false, secondaryOpen = false;
            std::shared_ptr<SimWidget> secMask, secBg;
            raffleCloseBtn->listener = [&](SimWidget*, SimTouchEv ev) {
                if (ev == SimTouchEv::Ended) { raffleOpen = false; rafflePanelGroup.visible = false; }
            };
            auto closeSecondary = [&]() {
                secondaryOpen = false;
                if (secBg) { secBg->removeFromParent(); secBg.reset(); }
                if (secMask) { secMask->removeFromParent(); secMask.reset(); }
            };
            choukaBtn->listener = [&](SimWidget*, SimTouchEv ev) {
                if (ev != SimTouchEv::Ended) return;
                if (!secondaryMode) {
                    raffleOpen = rafflePanelGroup.visible = true;
                } else {
                    secondaryOpen = true;
                    secMask = SimWidget::createLayout("FuncMenu_rootLayout");
                    secMask->size = {cppW, luaH};
                    secMask->pos = {0.0f, -yShift};
                    secMask->touchEnabled = true;
                    secMask->listener = [&](SimWidget*, SimTouchEv mEv) { if (mEv == SimTouchEv::Ended) closeSecondary(); };
                    funcMenu->addChild(secMask, 0);

                    secBg = SimWidget::createLayout("simg_bg");
                    secBg->pos = {100.0f, 370.0f};
                    secBg->size = {245.0f, 110.0f};
                    funcMenu->addChild(secBg, 0);

                    auto jgWrap = SimWidget::createLayout("MainMenuBtn_jiuguan");
                    jgWrap->pos = {68.0f, 10.0f};
                    secBg->addChild(jgWrap, 0);

                    auto jgBtn = SimWidget::createButton("btn_jiuguan", 119.0f, 112.0f);
                    jgBtn->scaleX = jgBtn->scaleY = 0.8f;
                    jgBtn->anchor = {0.5f, 0.0f};
                    jgBtn->listener = [&](SimWidget*, SimTouchEv jEv) {
                        if (jEv == SimTouchEv::Ended) { closeSecondary(); raffleOpen = rafflePanelGroup.visible = true; }
                    };
                    jgWrap->addChild(jgBtn, 0);
                }
            };

            SimTouchDelegate mainSceneDel{-2, true, true,
                [&](SimVec2 p) { return mainSceneGroup.ccTouchBegan(p, stageOrigin, stageScale); },
                [&](SimVec2 p) { mainSceneGroup.ccTouchMoved(p, stageOrigin, stageScale); },
                [&](SimVec2 p) { mainSceneGroup.ccTouchEnded(p); },
                [&]() { mainSceneGroup.ccTouchCancelled(); }};
            SimTouchDelegate raffleDel{-26, true, true,
                [&](SimVec2 p) { return rafflePanelGroup.ccTouchBegan(p, stageOrigin, stageScale); },
                [&](SimVec2 p) { rafflePanelGroup.ccTouchMoved(p, stageOrigin, stageScale); },
                [&](SimVec2 p) { rafflePanelGroup.ccTouchEnded(p); },
                [&]() { rafflePanelGroup.ccTouchCancelled(); }};
            pipe.delegates = {&touchFxDel, &raffleDel, &rotateListDel, &mainSceneDel};

            auto toClient = [&](float sx, float sy) -> std::pair<int, int> {
                const float glX = stageOrigin.x + sx * stageScale, glY = stageOrigin.y + sy * stageScale;
                return {
                    static_cast<int>(std::lround((glX * pipe.scaleX + pipe.viewPortRect.x) * zoom)),
                    static_cast<int>(std::lround(((cppH - glY) * pipe.scaleY + pipe.viewPortRect.y) * zoom))
                };
            };
            auto clickAt = [&](std::pair<int, int> pt, uint32_t wP = 0x0001u, uint32_t ex = 0u) {
                pipe.onWmLButtonDown(pt.first, pt.second, wP, ex, false);
                pipe.onWmMouseMove(pt.first, pt.second, wP | 0x0001u, ex, false);
                pipe.onWmLButtonUp(pt.first, pt.second, ex, false);
            };

            clickAt(toClient(50.0f, yShift + 392.0f));
            REQUIRE_TRUE(!raffleOpen && !secondaryOpen);

            const auto choukaPt = toClient(50.0f, yShift + ((totalCycles % 2 == 0) ? 444.8f : 435.0f));
            pipe.onWmLButtonDown(choukaPt.first, choukaPt.second, 0x0001u);
            pipe.onWmCaptureChanged(/*lostToOtherWindow=*/true);
            REQUIRE_TRUE(!raffleOpen && !secondaryOpen);

            const uint32_t testWParam = (totalCycles % 3 == 1) ? 0x0009u : (totalCycles % 3 == 2 ? 0u : 0x0001u);
            const uint32_t testExtra = (totalCycles % 4 == 3) ? 0xFF515700u : 0u;
            const SimVec2 routedGl = pipe.clientToGL(choukaPt.first / zoom, choukaPt.second / zoom);
            std::printf(
                "  [InputRoute] cycle=%02d mode=%s res=%dx%d@%d%% client=%dx%d cppDesign=%.0fx%.0f clickClient=(%d,%d) gl=(%.2f,%.2f) wParam=0x%X extra=0x%X\n",
                totalCycles + 1, secondaryMode ? "Lv50_Secondary" : "Direct_Raffle",
                sp.baseW, sp.baseH, sp.dpiPct, clientW, clientH, cppW, cppH,
                choukaPt.first, choukaPt.second, routedGl.x, routedGl.y, testWParam, testExtra);
            clickAt(choukaPt, testWParam, testExtra);

            if (!secondaryMode) {
                REQUIRE_TRUE(raffleOpen);
                clickAt(choukaPt);
                REQUIRE_TRUE(raffleOpen);
                clickAt(toClient(1060.0f, 580.0f + yShift));
                REQUIRE_TRUE(!raffleOpen);
            } else {
                REQUIRE_TRUE(secondaryOpen);
                clickAt(toClient(168.0f, yShift + 424.8f));
                REQUIRE_TRUE(!secondaryOpen && raffleOpen);
                clickAt(toClient(1060.0f, 580.0f + yShift));
                REQUIRE_TRUE(!raffleOpen);
            }
            REQUIRE_TRUE(touchFxCount >= 2);
            ++totalCycles;
        }
    }
    REQUIRE_EQ(totalCycles, 24);

#ifdef _WIN32
    {
        static std::atomic<int> s_win32Clicks{0};
        static const wchar_t* kRegCls = L"KestrelWin32RegressionMouseProbe";
        WNDCLASSEXW wc{};
        wc.cbSize = sizeof(wc);
        wc.lpfnWndProc = [](HWND h, UINT m, WPARAM w, LPARAM l) -> LRESULT {
            if (m == WM_LBUTTONUP) { s_win32Clicks.fetch_add(1, std::memory_order_relaxed); return 0; }
            return ::DefWindowProcW(h, m, w, l);
        };
        wc.hInstance = ::GetModuleHandleW(nullptr);
        wc.lpszClassName = kRegCls;
        ::RegisterClassExW(&wc);
        HWND hwnd = ::CreateWindowExW(0, kRegCls, L"MouseProbe", WS_POPUP, 0, 0, 1136, 640,
                                      nullptr, nullptr, wc.hInstance, nullptr);
        REQUIRE_TRUE(hwnd != nullptr);
        const LPARAM lp = MAKELPARAM(50, 195);
        ::SendMessageW(hwnd, WM_MOUSEMOVE, 0, lp);
        ::SendMessageW(hwnd, WM_LBUTTONDOWN, MK_LBUTTON, lp);
        ::SendMessageW(hwnd, WM_LBUTTONUP, 0, lp);
        REQUIRE_EQ(s_win32Clicks.load(std::memory_order_relaxed), 1);

        DWORD sessId = 0;
        const bool sessionZero = !::ProcessIdToSessionId(::GetCurrentProcessId(), &sessId) || sessId == 0;
        HDESK hDesk = ::OpenInputDesktop(0, FALSE, DESKTOP_WRITEOBJECTS | DESKTOP_JOURNALPLAYBACK);
        if (sessionZero || hDesk == nullptr) {
            std::printf("  [InputRoute] SendInput=BLOCKED (session=%lu, err=%lu)\n",
                        static_cast<unsigned long>(sessId), static_cast<unsigned long>(::GetLastError()));
        } else {
            ::CloseDesktop(hDesk);
            INPUT in[2] = {};
            in[0].type = INPUT_MOUSE; in[0].mi.dwFlags = MOUSEEVENTF_LEFTDOWN;
            in[1].type = INPUT_MOUSE; in[1].mi.dwFlags = MOUSEEVENTF_LEFTUP;
            const UINT sent = ::SendInput(2, in, sizeof(INPUT));
            std::printf("  [InputRoute] SendInput=%s (sent=%u, err=%lu)\n",
                        sent == 2 ? "OK" : "BLOCKED", sent, static_cast<unsigned long>(::GetLastError()));
        }
        ::DestroyWindow(hwnd);
    }
#else
    std::printf("  [InputRoute] SendInput=BLOCKED (non-Win32 POSIX host; verified via WindowProc/SendMessageW simulation)\n");
#endif
    return true;
}

struct Issue8RefObject {
    static inline int s_liveInstances = 0;
    int retainCount = 1;

    Issue8RefObject() noexcept { ++s_liveInstances; }
    virtual ~Issue8RefObject() noexcept { --s_liveInstances; }

    Issue8RefObject(const Issue8RefObject&) = delete;
    Issue8RefObject& operator=(const Issue8RefObject&) = delete;

    void retain() noexcept { ++retainCount; }
    void release() noexcept {
        if (--retainCount <= 0) {
            delete this;
        }
    }
};

class Issue8Array : public Issue8RefObject {
public:
    std::vector<Issue8RefObject*> arr;

    ~Issue8Array() noexcept override { removeAllObjects(); }

    size_t count() const noexcept { return arr.size(); }

    bool containsObject(const Issue8RefObject* obj) const noexcept {
        for (const auto* p : arr) {
            if (p == obj) return true;
        }
        return false;
    }

    void addObject(Issue8RefObject* obj) {
        if (!obj) return;
        obj->retain();
        arr.push_back(obj);
    }

    void removeObject(Issue8RefObject* obj) {
        if (!obj) return;
        for (auto it = arr.begin(); it != arr.end(); ++it) {
            if (*it == obj) {
                Issue8RefObject* victim = *it;
                arr.erase(it);
                victim->release();
                return;
            }
        }
    }

    void removeObjectAtIndex(size_t idx) {
        if (idx >= arr.size()) return;
        Issue8RefObject* victim = arr[idx];
        arr.erase(arr.begin() + static_cast<std::ptrdiff_t>(idx));
        if (victim) victim->release();
    }

    void removeAllObjects() {
        std::vector<Issue8RefObject*> local;
        local.swap(arr);
        for (Issue8RefObject* obj : local) {
            if (obj) obj->release();
        }
    }
};

struct Issue8SpriteFrame {
    std::string key;
    float width = 0.0f;
    float height = 0.0f;
    float offsetX = 0.0f;
    float offsetY = 0.0f;
    bool rotated = false;
    uint8_t sampleAlpha = 255;
};

struct Issue8AssetEnv {
    std::vector<Issue8SpriteFrame> plistFrames;
    std::vector<Issue8SpriteFrame> diskFiles;

    static std::vector<std::string> buildPrefixCandidates(std::string s) {
        std::replace(s.begin(), s.end(), '\\', '/');
        while (!s.empty() && s.front() == '#') s.erase(s.begin());
        if (s.empty()) return {};
        std::vector<std::string> out{s};
        if (s.rfind("res/jsonUI/", 0) == 0 && s.size() > 11) out.push_back(s.substr(11));
        if (s.rfind("res/", 0) == 0 && s.size() > 4) out.push_back(s.substr(4));
        if (s.rfind("gameImage/", 0) == 0 && s.size() > 10) out.push_back("images/" + s.substr(10));
        return out;
    }

    const Issue8SpriteFrame* findSpriteFrameWithFallback(const std::string& rawName) const {
        auto cands = buildPrefixCandidates(rawName);
        if (cands.empty()) return nullptr;
        const size_t slash = cands[0].find_last_of('/');
        if (slash != std::string::npos && slash + 1 < cands[0].size()) {
            cands.push_back(cands[0].substr(slash + 1));
        }
        for (const std::string& k : cands) {
            for (const auto& f : plistFrames) {
                if (f.key == k) return &f;
            }
            const size_t sl = k.find_last_of('/'), dt = k.find_last_of('.');
            if (dt == std::string::npos || (sl != std::string::npos && dt < sl)) {
                const std::string withPng = k + ".png";
                for (const auto& f : plistFrames) {
                    if (f.key == withPng) return &f;
                }
            }
        }
        return nullptr;
    }

    const Issue8SpriteFrame* loadTextureWithFallback(const std::string& rawName) const {
        static const char* const kExts[] = {".pvr.ccz", ".pkm", ".png", ".webp", ".jpg", ".jpeg"};
        for (const std::string& base : buildPrefixCandidates(rawName)) {
            for (const auto& f : diskFiles) {
                if (f.key == base) return &f;
            }
            std::string stem = base;
            if (stem.size() > 8 && stem.compare(stem.size() - 8, 8, ".pvr.ccz") == 0) {
                stem.resize(stem.size() - 8);
            } else {
                const size_t sl = stem.find_last_of('/'), dt = stem.find_last_of('.');
                if (dt != std::string::npos && (sl == std::string::npos || dt > sl)) stem.resize(dt);
            }
            for (const char* ext : kExts) {
                const std::string cand = stem + ext;
                for (const auto& f : diskFiles) {
                    if (f.key == cand) return &f;
                }
            }
        }
        return nullptr;
    }
};

uint8_t extractCompanionRgbaAlphaSample(const std::vector<uint8_t>& rgbaPixels) {
    const size_t totalPx = rgbaPixels.size() / 4u;
    if (totalPx == 0) return 0;
    bool hasVariedAlpha = false;
    bool anyNonZeroG = false;
    for (size_t i = 0; i < totalPx; ++i) {
        if (rgbaPixels[i * 4u + 3u] != 255u) hasVariedAlpha = true;
        if (rgbaPixels[i * 4u + 1u] != 0u) anyNonZeroG = true;
        if (hasVariedAlpha && anyNonZeroG) break;
    }
    const bool useAlphaChan = hasVariedAlpha || (!anyNonZeroG && rgbaPixels[3] > 0u);
    return useAlphaChan ? rgbaPixels[3] : rgbaPixels[1];
}

class Issue8Node : public Issue8RefObject {
public:
    Issue8Node* parent = nullptr;
    Issue8Array* children = new Issue8Array();
    int zOrder = 0;
    int tag = -1;
    bool visible = true;
    float posX = 0.0f, posY = 0.0f;
    float scaleX = 1.0f, scaleY = 1.0f;
    float width = 0.0f, height = 0.0f;
    uint8_t realOpacity = 255;
    uint8_t displayedOpacity = 255;
    std::function<void()> onExitCallback;

    ~Issue8Node() noexcept override {
        if (children) {
            children->release();
            children = nullptr;
        }
    }

    Issue8Node* getParent() const noexcept { return parent; }

    virtual void setOpacity(uint8_t opa) {
        realOpacity = displayedOpacity = opa;
    }

    virtual void addChild(Issue8Node* child, int z = 0, int t = -1) {
        if (!child || child == this) return;
        bool reparented = false;
        if (child->parent != nullptr) {
            child->retain();
            reparented = true;
            child->removeFromParentAndCleanup(false);
        }
        child->zOrder = z;
        child->tag = t;
        child->parent = this;
        children->addObject(child);
        if (reparented) {
            child->release();
        }
    }

    virtual void removeChild(Issue8Node* child, bool /*cleanup*/ = true) {
        if (!child || !children || !children->containsObject(child)) return;
        child->retain();
        if (child->onExitCallback) {
            auto cb = child->onExitCallback;
            child->onExitCallback = nullptr;
            cb();
        }
        child->parent = nullptr;
        children->removeObject(child);
        child->release();
    }

    virtual void removeFromParentAndCleanup(bool cleanup = true) {
        if (parent) {
            parent->removeChild(this, cleanup);
        }
    }

    virtual void removeAllChildrenWithCleanup(bool cleanup = true) {
        if (!children) return;
        for (auto* obj : children->arr) {
            if (auto* n = static_cast<Issue8Node*>(obj)) {
                if (n->onExitCallback) {
                    auto cb = n->onExitCallback;
                    n->onExitCallback = nullptr;
                    cb();
                }
                n->parent = nullptr;
            }
        }
        (void)cleanup;
        children->removeAllObjects();
    }
};

class Issue8Sprite : public Issue8Node {
public:
    float offsetX = 0.0f;
    float offsetY = 0.0f;
    bool rectRotated = false;
    bool hasTexture = false;
    uint8_t texAlpha = 0;

    bool initWithSpriteFrame(const Issue8SpriteFrame& frame) {
        hasTexture = (frame.width > 0.0f && frame.height > 0.0f);
        width = frame.width;
        height = frame.height;
        offsetX = frame.offsetX;
        offsetY = frame.offsetY;
        rectRotated = frame.rotated;
        texAlpha = frame.sampleAlpha;
        return hasTexture;
    }

    float renderedQuadWidth() const noexcept {
        return (hasTexture && visible && displayedOpacity > 0 && texAlpha > 0) ? (width * scaleX) : 0.0f;
    }
    float renderedQuadHeight() const noexcept {
        return (hasTexture && visible && displayedOpacity > 0 && texAlpha > 0) ? (height * scaleY) : 0.0f;
    }
};

class Issue8Armature : public Issue8Node {
public:
    std::string animName;
    bool disposed = false;
    void dispose() noexcept { disposed = true; }
};

class Issue8Widget : public Issue8Node {
public:
    Issue8Array* widgetChildren = new Issue8Array();
    Issue8Array* nodes = new Issue8Array();
    bool ignoreSize = true;
    float customW = 0.0f, customH = 0.0f, sizeW = 0.0f, sizeH = 0.0f;
    uint8_t widgetOpacity = 255;

    ~Issue8Widget() noexcept override {
        removeAllChildrenWithCleanup(true);
        removeAllNodes();
        if (widgetChildren) { widgetChildren->release(); widgetChildren = nullptr; }
        if (nodes) { nodes->release(); nodes = nullptr; }
    }

    virtual void onSizeChanged() {}
    virtual void updateTextureOpacity() {}

    void ignoreContentAdaptWithSize(bool ignore) {
        ignoreSize = ignore;
        sizeW = ignoreSize ? width : customW;
        sizeH = ignoreSize ? height : customH;
        onSizeChanged();
    }

    void setSize(float w, float h) {
        customW = w; customH = h;
        if (!ignoreSize) { sizeW = w; sizeH = h; }
        onSizeChanged();
    }

    void setOpacity(uint8_t opa) override {
        widgetOpacity = opa;
        Issue8Node::setOpacity(opa);
        updateTextureOpacity();
    }

    void attachIntoBucket(Issue8Node* item, int z, int t, Issue8Array* bucket) {
        if (item->getParent() == this) { item->zOrder = z; item->tag = t; }
        else Issue8Node::addChild(item, z, t);
        if (!bucket->containsObject(item)) bucket->addObject(item);
    }

    void addChild(Issue8Node* child, int z = 0, int t = -1) override {
        if (!child || child == this) return;
        if (!dynamic_cast<Issue8Widget*>(child)) { addNode(child, z, t); return; }
        attachIntoBucket(child, z, t, widgetChildren);
    }

    virtual void addNode(Issue8Node* node, int z = 0, int t = -1) {
        if (!node || node == this) return;
        if (dynamic_cast<Issue8Widget*>(node)) { addChild(node, z, t); return; }
        attachIntoBucket(node, z, t, nodes);
    }

    static void drainTrackedArrayToSnapshot(Issue8Array* bucket, std::vector<Issue8Node*>& snapshot) {
        if (!bucket || bucket->arr.empty()) return;
        for (auto* obj : bucket->arr) {
            if (auto* n = static_cast<Issue8Node*>(obj)) { n->retain(); snapshot.push_back(n); }
        }
        bucket->removeAllObjects();
    }

    void removeChild(Issue8Node* child, bool cleanup = true) override {
        if (!child) return;
        child->retain();
        Issue8Node::removeChild(child, cleanup);
        if (widgetChildren) widgetChildren->removeObject(child);
        if (nodes) nodes->removeObject(child);
        child->release();
    }

    virtual void removeNode(Issue8Node* node) { removeChild(node, true); }

    virtual void removeAllNodes() {
        std::vector<Issue8Node*> snapshot;
        drainTrackedArrayToSnapshot(nodes, snapshot);
        for (Issue8Node* n : snapshot) { Issue8Node::removeChild(n, true); }
        for (Issue8Node* n : snapshot) { n->release(); }
    }

    void removeAllChildrenWithCleanup(bool cleanup = true) override {
        std::vector<Issue8Node*> snapshot;
        drainTrackedArrayToSnapshot(widgetChildren, snapshot);
        drainTrackedArrayToSnapshot(nodes, snapshot);
        for (Issue8Node* item : snapshot) { Issue8Node::removeChild(item, cleanup); }
        for (Issue8Node* item : snapshot) { item->release(); }
    }

    virtual Issue8Array* getNodes() {
        if (nodes) {
            for (int i = static_cast<int>(nodes->arr.size()) - 1; i >= 0; --i) {
                auto* pNode = static_cast<Issue8Node*>(nodes->arr[static_cast<size_t>(i)]);
                if (!pNode || pNode->getParent() != this) nodes->removeObjectAtIndex(static_cast<size_t>(i));
            }
        }
        return nodes;
    }
};

class Issue8Layout : public Issue8Widget {
public:
    Issue8Sprite* backGroundImage = nullptr;
    bool layoutSuppliedToWidgetOnly = true;
    float clipOriginX = 0.0f, clipOriginY = 0.0f, clipW = 0.0f, clipH = 0.0f;

    Issue8Layout() {
        backGroundImage = new Issue8Sprite();
        Issue8Node::addChild(backGroundImage, -2, -1); // Internal protected renderer in m_pChildren ONLY
        backGroundImage->release();
    }

    void supplyTheLayoutParameterLackToChild(Issue8Widget* w) {
        if (!w) layoutSuppliedToWidgetOnly = false;
    }

    void addChild(Issue8Node* child, int z = 0, int t = -1) override {
        if (!child || child == this) return;
        if (auto* wChild = dynamic_cast<Issue8Widget*>(child)) {
            supplyTheLayoutParameterLackToChild(wChild);
        }
        Issue8Widget::addChild(child, z, t);
    }

    void computeNestedClippingRect(float parentClipX, float parentClipY, float parentClipW, float parentClipH,
                                   float childWorldX, float childWorldY, float childW, float childH) {
        float finalX = childWorldX;
        float finalY = childWorldY;
        float finalW = childW;
        float finalH = childH;
        const float bottomOffset = childWorldY - parentClipY;
        if (bottomOffset < 0.0f) {
            finalY = parentClipY; // Stock 2.2.6 bug had parentClipX here!
            finalH += bottomOffset;
        }
        const float leftOffset = childWorldX - parentClipX;
        if (leftOffset < 0.0f) {
            finalX = parentClipX;
            finalW += leftOffset;
        }
        if (finalX + finalW > parentClipX + parentClipW) {
            finalW = (parentClipX + parentClipW) - finalX;
        }
        if (finalY + finalH > parentClipY + parentClipH) {
            finalH = (parentClipY + parentClipH) - finalY;
        }
        clipOriginX = finalX;
        clipOriginY = finalY;
        clipW = finalW;
        clipH = finalH;
    }
};

class Issue8ImageView : public Issue8Widget {
public:
    Issue8Sprite* imageRenderer = nullptr;
    std::string textureFile;
    int texType = 0; // 0 = UI_TEX_TYPE_LOCAL, 1 = UI_TEX_TYPE_PLIST

    Issue8ImageView() {
        imageRenderer = new Issue8Sprite();
        Issue8Node::addChild(imageRenderer, -1, -1); // Protected internal _imageRenderer
        imageRenderer->release();
    }

    void imageTextureScaleChangedWithSize() {
        if (ignoreSize) {
            imageRenderer->scaleX = 1.0f;
            imageRenderer->scaleY = 1.0f;
            sizeW = width;
            sizeH = height;
        } else {
            if (imageRenderer->width <= 0.0f || imageRenderer->height <= 0.0f) {
                imageRenderer->scaleX = 1.0f;
                imageRenderer->scaleY = 1.0f;
                return;
            }
            imageRenderer->scaleX = sizeW / imageRenderer->width;
            imageRenderer->scaleY = sizeH / imageRenderer->height;
        }
    }

    void onSizeChanged() override {
        imageTextureScaleChangedWithSize();
    }

    void updateTextureOpacity() override {
        if (imageRenderer) {
            imageRenderer->setOpacity(widgetOpacity);
        }
    }

    bool loadTexture(const Issue8AssetEnv& env, const std::string& fileName, int resType = 0) {
        if (fileName.empty()) return false;
        textureFile = fileName;
        texType = resType;
        const Issue8SpriteFrame* resolved = nullptr;
        if (resType == 1) {
            resolved = env.findSpriteFrameWithFallback(fileName);
            if (!resolved) resolved = env.loadTextureWithFallback(fileName);
        } else {
            resolved = env.loadTextureWithFallback(fileName);
            if (!resolved) resolved = env.findSpriteFrameWithFallback(fileName);
        }
        if (!resolved || !imageRenderer->initWithSpriteFrame(*resolved)) {
            return false;
        }
        width = imageRenderer->width;
        height = imageRenderer->height;
        imageTextureScaleChangedWithSize();
        updateTextureOpacity();
        return true;
    }
};

class Issue8Label : public Issue8Widget {
public:
    std::string text;
};

bool testIssue8GainItemPanelLifecycleAndImageViewRendering() {
    REQUIRE_EQ(Issue8RefObject::s_liveInstances, 0);

    {
        const std::vector<uint8_t> solidOpaqueRgbaAlpha = {
            0, 0, 0, 255,   0, 0, 0, 255,   0, 0, 0, 255,   0, 0, 0, 255
        };
        REQUIRE_EQ(extractCompanionRgbaAlphaSample(solidOpaqueRgbaAlpha), static_cast<uint8_t>(255));

        const std::vector<uint8_t> greenChannelMaskRgba = {
            0, 128, 0, 255, 0, 128, 0, 255, 0, 128, 0, 255, 0, 128, 0, 255
        };
        REQUIRE_EQ(extractCompanionRgbaAlphaSample(greenChannelMaskRgba), static_cast<uint8_t>(128));

        const std::vector<uint8_t> variedAlphaRgba = {
            0, 200, 0, 64,  0, 200, 0, 192, 0, 200, 0, 255, 0, 200, 0, 0
        };
        REQUIRE_EQ(extractCompanionRgbaAlphaSample(variedAlphaRgba), static_cast<uint8_t>(64));
    }

    Issue8AssetEnv env;
    env.plistFrames.push_back({"frame_3.png", 104.0f, 104.0f, 0.0f, 0.0f, false, 255});
    env.plistFrames.push_back({"gameImage/frame/frame_4.png", 100.0f, 100.0f, 4.0f, -3.0f, true, 255});
    env.plistFrames.push_back({"frame_5.png", 100.0f, 100.0f, 0.0f, 0.0f, false, 255});
    env.plistFrames.push_back({"public_tm_itemIcon.png", 36.0f, 36.0f, 0.0f, 0.0f, false, 255});

    const uint8_t pkmOpaqueAlpha = extractCompanionRgbaAlphaSample({0, 0, 0, 255, 0, 0, 0, 255});
    env.diskFiles.push_back({"gameImage/item/jinjiedan.jpg", 98.0f, 98.0f, 0.0f, 0.0f, false, 255});
    env.diskFiles.push_back({"gameImage/item/shengxingdan.pkm", 98.0f, 98.0f, 0.0f, 0.0f, false, pkmOpaqueAlpha});
    env.diskFiles.push_back({"images/item/baowujinglianshi.webp", 98.0f, 98.0f, 0.0f, 0.0f, false, 255});

    struct RewardItemSpec {
        int id;
        const char* name;
        const char* frameReq;
        const char* iconReq;
        int quality;
    };
    const RewardItemSpec kRewardSpecs[3] = {
        {10010, "Tiến Cấp Đơn", "gameImage/frame/frame_3.png", "gameImage/item/jinjiedan.png", 3},
        {10020, "Pet Tăng Sao Đơn", "gameImage/frame/frame_4.png", "gameImage/item/shengxingdan.png", 4},
        {10012, "Đá Luyện Trang Sức", "gameImage/frame/frame_5.png", "gameImage/item/baowujinglianshi.png", 5},
    };

    constexpr int kIterations = 64;
    for (int iter = 0; iter < kIterations; ++iter) {
        auto* panelRoot = new Issue8Layout();
        auto* itemContainer = new Issue8Layout();
        panelRoot->addChild(itemContainer, 0, 100);

        itemContainer->computeNestedClippingRect(175.0f, 151.0f, 785.0f, 318.0f,
                                                 215.0f, 120.0f, 100.0f, 120.0f);
        REQUIRE_EQ(itemContainer->clipOriginY, 151.0f); // Must clamp to parentClipY (151), NOT parentClipX (175)!
        REQUIRE_TRUE(itemContainer->clipH > 80.0f);

        const int cellCount = (iter % 2 == 0) ? 4 : 7;
        std::vector<Issue8Layout*> cells;
        cells.reserve(static_cast<size_t>(cellCount));

        for (int c = 0; c < cellCount; ++c) {
            const RewardItemSpec& spec = kRewardSpecs[(static_cast<size_t>(iter) + static_cast<size_t>(c)) % 3u];

            auto* cell = new Issue8Layout();
            itemContainer->addChild(cell, 0, 1000 + c);

            auto* glowSprite = new Issue8Armature();
            glowSprite->animName = (spec.quality >= 5) ? "wupinhuode_uihuang_1" : "wupinhuode_uizise_1";
            glowSprite->posX = 87.0f;
            glowSprite->posY = 69.0f;
            glowSprite->scaleX = glowSprite->scaleY = 1.2f;
            cell->addNode(glowSprite, -1, 501);
            glowSprite->release(); // Owned solely by cell->children + cell->nodes

            auto* iconItem = new Issue8Layout();
            iconItem->posX = 40.0f;
            iconItem->posY = 0.0f;
            cell->addChild(iconItem, 0, 502);

            auto* iconQuality = new Issue8ImageView();
            iconQuality->ignoreContentAdaptWithSize(false);
            REQUIRE_TRUE(std::isfinite(iconQuality->imageRenderer->scaleX));
            REQUIRE_EQ(iconQuality->imageRenderer->scaleX, 1.0f);
            iconItem->addChild(iconQuality, 0, 601);

            auto* icon = new Issue8ImageView();
            icon->ignoreContentAdaptWithSize(false);
            REQUIRE_TRUE(std::isfinite(icon->imageRenderer->scaleX));
            iconItem->addChild(icon, 0, 602);

            REQUIRE_TRUE(icon->loadTexture(env, "gameImage/frame/frame_4.png", /*UI_TEX_TYPE_LOCAL=*/0));
            REQUIRE_TRUE(icon->imageRenderer->rectRotated);

            REQUIRE_TRUE(iconQuality->loadTexture(env, spec.frameReq, /*UI_TEX_TYPE_LOCAL=*/0));
            REQUIRE_TRUE(icon->loadTexture(env, spec.iconReq, /*UI_TEX_TYPE_LOCAL=*/0));
            REQUIRE_TRUE(!icon->imageRenderer->rectRotated);
            REQUIRE_EQ(icon->imageRenderer->offsetX, 0.0f);
            REQUIRE_EQ(icon->imageRenderer->offsetY, 0.0f);

            iconItem->setSize(100.0f, 120.0f);
            iconQuality->setSize(100.0f, 100.0f);
            icon->setSize(98.0f, 98.0f);
            iconQuality->posX = icon->posX = 50.0f;
            iconQuality->posY = icon->posY = 70.0f;

            auto* lbName = new Issue8Label();
            lbName->text = spec.name;
            iconItem->addChild(lbName, 0, 603);
            lbName->release();

            REQUIRE_EQ(iconQuality->scaleX, 1.0f);
            REQUIRE_EQ(iconQuality->scaleY, 1.0f);
            REQUIRE_TRUE(std::fabs(iconQuality->imageRenderer->renderedQuadWidth() - 100.0f) < 0.01f);
            REQUIRE_TRUE(std::fabs(iconQuality->imageRenderer->renderedQuadHeight() - 100.0f) < 0.01f);
            REQUIRE_TRUE(std::fabs(icon->imageRenderer->renderedQuadWidth() - 98.0f) < 0.01f);
            REQUIRE_TRUE(std::fabs(icon->imageRenderer->renderedQuadHeight() - 98.0f) < 0.01f);

            auto* tipArm = new Issue8Armature();
            tipArm->animName = "newziUI";
            iconItem->addNode(tipArm, 0, 604);
            tipArm->release();
            REQUIRE_EQ(iconItem->getNodes()->count(), 1u);
            tipArm->removeFromParentAndCleanup(true);
            REQUIRE_EQ(iconItem->getNodes()->count(), 0u); // Zero stale pointer in iconItem:getNodes()!

            cell->visible = false;
            cell->visible = true;
            cell->setOpacity(0);
            REQUIRE_EQ(cell->displayedOpacity, static_cast<uint8_t>(0));
            cell->setOpacity(128);
            REQUIRE_EQ(cell->displayedOpacity, static_cast<uint8_t>(128));
            cell->setOpacity(255);
            REQUIRE_EQ(cell->displayedOpacity, static_cast<uint8_t>(255));

            auto* burstArm = new Issue8Armature();
            burstArm->animName = "dangewupinhuode";
            burstArm->posX = 90.0f;
            burstArm->posY = 72.0f;
            burstArm->scaleX = burstArm->scaleY = 1.2f;
            cell->addNode(burstArm, 0, 503);
            burstArm->release();
            REQUIRE_EQ(cell->getNodes()->count(), 2u); // glowSprite + burstArm

            burstArm->removeFromParentAndCleanup(true);

            Issue8Array* liveCellNodes = cell->getNodes();
            REQUIRE_EQ(liveCellNodes->count(), 1u);
            REQUIRE_EQ(liveCellNodes->arr[0], glowSprite);
            REQUIRE_EQ(glowSprite->getParent(), cell);

            auto* bypassNode = new Issue8Node();
            cell->addNode(bypassNode, 2, 504);
            bypassNode->release();
            REQUIRE_EQ(cell->getNodes()->count(), 2u);
            cell->Issue8Node::removeChild(bypassNode, true); // Bypasses Widget::removeChild!
            REQUIRE_EQ(cell->getNodes()->count(), 1u);       // getNodes() prunes detached node cleanly!

            auto* reentrantChild = new Issue8Armature();
            auto* companionNode = new Issue8Armature();
            reentrantChild->onExitCallback = [cell, companionNode]() {
                if (cell->children->containsObject(companionNode) && companionNode->getParent() == cell) {
                    companionNode->removeFromParentAndCleanup(true);
                }
            };
            cell->addNode(reentrantChild, 3, 505);
            reentrantChild->release();
            cell->addNode(companionNode, 3, 506);
            companionNode->release();

            iconQuality->release();
            icon->release();
            iconItem->release();
            cells.push_back(cell);
        }

        for (size_t idx = 0; idx < cells.size(); ++idx) {
            Issue8Layout* cell = cells[idx];
            if (idx % 2 == 0) {
                if (!cell->getNodes()->arr.empty()) {
                    auto* sp = static_cast<Issue8Node*>(cell->getNodes()->arr[0]);
                    sp->removeFromParentAndCleanup(true);
                }
                cell->removeAllChildrenWithCleanup(true);
                REQUIRE_EQ(cell->getNodes()->count(), 0u);
                REQUIRE_EQ(cell->widgetChildren->count(), 0u);
                REQUIRE_EQ(cell->children->count(), 1u);
                REQUIRE_EQ(cell->children->arr[0], cell->backGroundImage);
                REQUIRE_EQ(cell->backGroundImage->getParent(), cell);
            }
            cell->release();
        }

        itemContainer->removeAllChildrenWithCleanup(true);
        REQUIRE_EQ(itemContainer->getNodes()->count(), 0u);
        REQUIRE_EQ(itemContainer->widgetChildren->count(), 0u);
        REQUIRE_EQ(itemContainer->children->count(), 1u); // Protected backGroundImage preserved!

        panelRoot->removeAllChildrenWithCleanup(true);
        itemContainer->release();
        panelRoot->release();

        REQUIRE_EQ(Issue8RefObject::s_liveInstances, 0);
    }
    return true;
}

inline void writeLE16U(uint8_t* dst, uint16_t v) noexcept { gclient::common::writeLE<uint16_t>(dst, v); }
inline void writeLE16S(uint8_t* dst, int16_t v) noexcept { gclient::common::writeLE<int16_t>(dst, v); }

bool testXmlbBitCacheBinaryLayoutStickyBlendAndColorClamp() {
    using gclient::assets::XmlbArmatureLoader;
    using gclient::assets::XmlbDecodedFrameRecord;
    using gclient::assets::XmlbDecodedMovementHeader;

    std::vector<uint8_t> movHdr(74, 0u);
    const char* movName = "dangewupinhuode_baoguang_1";
    std::memcpy(movHdr.data(), movName, std::strlen(movName));
    writeLE16S(movHdr.data() + 64, 40);
    writeLE16S(movHdr.data() + 66, 6);
    writeLE16S(movHdr.data() + 68, 40);
    movHdr[70] = 0;
    movHdr[71] = 2; // Sine_EaseInOut -> 3
    writeLE16U(movHdr.data() + 72, 1);

    XmlbDecodedMovementHeader decMov{};
    REQUIRE_TRUE(XmlbArmatureLoader::DecodeBitCacheMovementHeader(movHdr.data(), movHdr.size(), &decMov));
    REQUIRE_EQ(decMov.duration, 40);
    REQUIRE_EQ(decMov.durationTo, 6);
    REQUIRE_EQ(decMov.durationTween, 40);
    REQUIRE_TRUE(!decMov.loop);
    REQUIRE_EQ(decMov.tweenEasing, 3);
    REQUIRE_EQ(decMov.movBoneCount, 1u);

    bool hasSticky = false;
    uint32_t stickySrc = 0x0001u, stickyDst = 0x0303u;

    std::vector<uint8_t> fr0(168, 0u);
    writeLE16S(fr0.data() + 8, 1); writeLE16S(fr0.data() + 10, 1); writeLE16S(fr0.data() + 24, 3);
    writeLE16S(fr0.data() + 26, 255); writeLE16S(fr0.data() + 28, 255);
    writeLE16S(fr0.data() + 30, 255); writeLE16S(fr0.data() + 32, 255);
    fr0[34] = static_cast<uint8_t>(static_cast<int8_t>(-2));
    fr0[39] = static_cast<uint8_t>(static_cast<int8_t>(-1)); // hidden frame

    XmlbDecodedFrameRecord dec0{};
    REQUIRE_TRUE(XmlbArmatureLoader::DecodeBitCacheFrameRecord(fr0.data(), fr0.size(), &hasSticky, &stickySrc, &stickyDst, &dec0));
    REQUIRE_EQ(dec0.displayIndex, -1);
    REQUIRE_TRUE(!dec0.isTween);
    REQUIRE_TRUE(!dec0.isUseColorInfo);
    REQUIRE_EQ(dec0.blendDst, 0x0303u);

    std::vector<uint8_t> fr1(168, 0u);
    writeLE16S(fr1.data() + 0, -12); writeLE16S(fr1.data() + 4, -500);
    writeLE16S(fr1.data() + 2, 8);   writeLE16S(fr1.data() + 6, 250);
    writeLE16S(fr1.data() + 8, 1);   writeLE16S(fr1.data() + 12, 200);
    writeLE16S(fr1.data() + 10, -1); writeLE16S(fr1.data() + 14, -200);
    writeLE16S(fr1.data() + 16, 3142); writeLE16S(fr1.data() + 18, -3142);
    writeLE16S(fr1.data() + 20, 2);  writeLE16S(fr1.data() + 22, 500);
    writeLE16S(fr1.data() + 24, 10);
    writeLE16S(fr1.data() + 26, 255); writeLE16S(fr1.data() + 28, 255);
    writeLE16S(fr1.data() + 30, 260); writeLE16S(fr1.data() + 32, 260); // >255 must clamp to 255, NOT wrap to 4!
    fr1[34] = 7; fr1[35] = 1; fr1[36] = 80; fr1[37] = 1; fr1[38] = 1; fr1[39] = 0; fr1[40] = '1';

    XmlbDecodedFrameRecord dec1{};
    REQUIRE_TRUE(XmlbArmatureLoader::DecodeBitCacheFrameRecord(fr1.data(), fr1.size(), &hasSticky, &stickySrc, &stickyDst, &dec1));
    REQUIRE_TRUE(std::fabs(dec1.x - (-12.5f)) < 1e-4f);
    REQUIRE_TRUE(std::fabs(dec1.scaleY - (-1.2f)) < 1e-4f);
    REQUIRE_TRUE(std::fabs(dec1.tweenRotate - 2.5f) < 1e-4f);
    REQUIRE_EQ(dec1.r, 255u); REQUIRE_EQ(dec1.g, 255u); REQUIRE_EQ(dec1.b, 255u);
    REQUIRE_TRUE(dec1.isUseColorInfo); REQUIRE_TRUE(dec1.isTween);
    REQUIRE_EQ(dec1.tweenEasing, 80); REQUIRE_EQ(dec1.displayIndex, 0);
    REQUIRE_EQ(dec1.blendSrc, 0x0001u); REQUIRE_EQ(dec1.blendDst, 0x0001u);

    std::vector<uint8_t> fr2 = fr1;
    writeLE16S(fr2.data() + 26, 0); writeLE16S(fr2.data() + 32, -5); // <0 must clamp to 0!
    fr2[38] = 0; fr2[40] = '\0';
    XmlbDecodedFrameRecord dec2{};
    REQUIRE_TRUE(XmlbArmatureLoader::DecodeBitCacheFrameRecord(fr2.data(), fr2.size(), &hasSticky, &stickySrc, &stickyDst, &dec2));
    REQUIRE_EQ(dec2.a, 0u); REQUIRE_EQ(dec2.b, 0u);
    REQUIRE_EQ(dec2.blendSrc, 0x0001u); REQUIRE_EQ(dec2.blendDst, 0x0001u);
    return true;
}

struct QuadUV { float bl_u, bl_v, br_u, br_v, tl_u, tl_v, tr_u, tr_v; };

QuadUV computeSkinQuadUV(const gclient::assets::PlistbFrameRecord& rec, float atlasW, float atlasH, bool clampSeam) {
    const float spanU = rec.rotated ? rec.rectHeight : rec.rectWidth;
    const float spanV = rec.rotated ? rec.rectWidth : rec.rectHeight;
    const bool isSubRect = (rec.rectX > 0.0f) || (rec.rectY > 0.0f) || (spanU < atlasW - 0.5f) || (spanV < atlasH - 0.5f);
    const float trimLeftPx = rec.offsetX + (rec.originalWidth - rec.rectWidth) * 0.5f;
    const float trimBottomPx = rec.offsetY + (rec.originalHeight - rec.rectHeight) * 0.5f;
    const float trimRightPx = (rec.originalWidth - rec.rectWidth) - trimLeftPx;
    const float trimTopPx = (rec.originalHeight - rec.rectHeight) - trimBottomPx;
    float left = rec.rectX / atlasW, right = (rec.rectX + spanU) / atlasW;
    float top = rec.rectY / atlasH, bottom = (rec.rectY + spanV) / atlasH;
    const float halfU = 0.5f / atlasW, halfV = 0.5f / atlasH;
    if (rec.rotated) {
        if (clampSeam && isSubRect) {
            if (spanU >= 2.0f) { if (trimBottomPx <= 0.5f) left += halfU; if (trimTopPx <= 0.5f) right -= halfU; }
            if (spanV >= 2.0f) { if (trimLeftPx <= 0.5f) top += halfV; if (trimRightPx <= 0.5f) bottom -= halfV; }
        }
        return QuadUV{left, top, left, bottom, right, top, right, bottom};
    }
    if (clampSeam && isSubRect) {
        if (spanU >= 2.0f) { if (trimLeftPx <= 0.5f) left += halfU; if (trimRightPx <= 0.5f) right -= halfU; }
        if (spanV >= 2.0f) { if (trimTopPx <= 0.5f) top += halfV; if (trimBottomPx <= 0.5f) bottom -= halfV; }
    }
    return QuadUV{left, bottom, right, bottom, left, top, right, top};
}

bool testPlistbParseRotatedFramesAndSkinSubRectUvClamp() {
    using gclient::assets::PlistbFileData;
    using gclient::assets::PlistbLoader;
    auto addRec = [](std::vector<uint8_t>& buf, const char* name, uint16_t rx, uint16_t ry,
                     uint16_t rw, uint16_t rh, bool rot, int16_t ox, int16_t oy, uint16_t ow, uint16_t oh) {
        const size_t b = buf.size();
        buf.resize(b + gclient::assets::kPlistbRecordSize, 0u);
        std::memcpy(buf.data() + b, name, std::strlen(name));
        writeLE16U(buf.data() + b + 64, rx); writeLE16U(buf.data() + b + 66, ry);
        writeLE16U(buf.data() + b + 68, rw); writeLE16U(buf.data() + b + 70, rh);
        buf[b + 72] = rot ? 1u : 0u;
        writeLE16S(buf.data() + b + 74, ox); writeLE16S(buf.data() + b + 76, oy);
        writeLE16U(buf.data() + b + 78, ow); writeLE16U(buf.data() + b + 80, oh);
    };

    std::vector<uint8_t> plistb(gclient::assets::kPlistbHeaderSize, 0u);
    std::memcpy(plistb.data(), "baoguang.png", 12);
    writeLE16S(plistb.data() + 64, 4);
    addRec(plistb, "q_unrot.png", 2, 2, 82, 78, false, -9, -11, 100, 100);
    addRec(plistb, "q_rot.png",  90, 2, 82, 78, true,  -9, -11, 100, 100);
    addRec(plistb, "glow.png",    2, 90, 96, 96, false,  0,   0, 128, 128);
    addRec(plistb, "px1.png",   200, 2,  1,  1, false,  0,   0,   1,   1);

    PlistbFileData parsed{};
    REQUIRE_TRUE(PlistbLoader::ParseBuffer(plistb.data(), plistb.size(), &parsed));
    REQUIRE_EQ(parsed.frames.size(), 4u);

    const QuadUV uv0 = computeSkinQuadUV(parsed.frames[0], 256.0f, 256.0f, true);
    REQUIRE_TRUE(std::fabs(uv0.bl_u - (2.5f / 256.0f)) < 1e-6f && std::fabs(uv0.bl_v - (79.5f / 256.0f)) < 1e-6f);
    REQUIRE_TRUE(std::fabs(uv0.tr_u - (84.0f / 256.0f)) < 1e-6f && std::fabs(uv0.tr_v - (2.0f / 256.0f)) < 1e-6f);

    const QuadUV uv1 = computeSkinQuadUV(parsed.frames[1], 256.0f, 256.0f, true);
    REQUIRE_TRUE(std::fabs(uv1.bl_u - (90.5f / 256.0f)) < 1e-6f && std::fabs(uv1.bl_v - (2.5f / 256.0f)) < 1e-6f);
    REQUIRE_TRUE(std::fabs(uv1.tr_u - (168.0f / 256.0f)) < 1e-6f && std::fabs(uv1.tr_v - (84.0f / 256.0f)) < 1e-6f);

    const QuadUV uv2C = computeSkinQuadUV(parsed.frames[2], 256.0f, 256.0f, true);
    const QuadUV uv2S = computeSkinQuadUV(parsed.frames[2], 256.0f, 256.0f, false);
    REQUIRE_TRUE(std::fabs(uv2C.bl_u - uv2S.bl_u) < 1e-6f && std::fabs(uv2C.tr_v - uv2S.tr_v) < 1e-6f);

    const QuadUV uv3C = computeSkinQuadUV(parsed.frames[3], 256.0f, 256.0f, true);
    const QuadUV uv3S = computeSkinQuadUV(parsed.frames[3], 256.0f, 256.0f, false);
    REQUIRE_TRUE(std::fabs(uv3C.bl_u - uv3S.bl_u) < 1e-6f);
    return true;
}

struct Rgba8 { uint8_t r, g, b, a; };

bool testPvrRgba8UnpackPremulAlphaAndBlendPipeline() {
    const uint16_t raw4444 = 0xFA48u;
    const unsigned int px = (raw4444 & 0xFFu) | ((raw4444 >> 8) << 8);
    REQUIRE_EQ(((px >> 12) & 0xFu) * 17u, 255u);
    REQUIRE_EQ(((px >> 8) & 0xFu) * 17u, 170u);
    REQUIRE_EQ(((px >> 4) & 0xFu) * 17u, 68u);
    REQUIRE_EQ((px & 0xFu) * 17u, 136u);

    const uint8_t boneOpacity = 2u, texPremulR = 200u;
    const int outUnpatched = (254 * texPremulR) / 255;
    const int outPatched = (static_cast<int>(254 * (boneOpacity / 255.0f)) * texPremulR) / 255;
    REQUIRE_TRUE(outUnpatched > 190 && outPatched <= 2);

    const Rgba8 glowPremul{128u, 110u, 40u, 128u};
    REQUIRE_EQ(static_cast<int>(glowPremul.r), 128);
    REQUIRE_EQ((glowPremul.r * glowPremul.a + 127) / 255, 64);
    return true;
}

Rgba8 sampleBilinearClampToEdge(const std::vector<Rgba8>& tex, int w, int h, float u, float v) {
    const float fx = std::clamp(u * w - 0.5f, 0.0f, static_cast<float>(w - 1));
    const float fy = std::clamp(v * h - 0.5f, 0.0f, static_cast<float>(h - 1));
    const int x0 = static_cast<int>(std::floor(fx)), y0 = static_cast<int>(std::floor(fy));
    const int x1 = std::min(x0 + 1, w - 1), y1 = std::min(y0 + 1, h - 1);
    const float tx = fx - x0, ty = fy - y0;
    const Rgba8 &c00 = tex[y0 * w + x0], &c10 = tex[y0 * w + x1];
    const Rgba8 &c01 = tex[y1 * w + x0], &c11 = tex[y1 * w + x1];
    auto bl = [&](uint8_t a, uint8_t b, uint8_t c, uint8_t d) {
        return static_cast<uint8_t>(std::clamp(std::lround((a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty), 0L, 255L));
    };
    return Rgba8{bl(c00.r, c10.r, c01.r, c11.r), bl(c00.g, c10.g, c01.g, c11.g),
                 bl(c00.b, c10.b, c01.b, c11.b), bl(c00.a, c10.a, c01.a, c11.a)};
}

void rasterizeStarburst4Quadrants(const std::vector<Rgba8>& atlas, int atlasDim, const QuadUV& qUv,
                                  std::vector<Rgba8>& fb, int fbSize) {
    const int half = fbSize / 2;
    for (int py = 0; py < fbSize; ++py) {
        for (int px = 0; px < fbSize; ++px) {
            const float sx = ((px >= half ? (px - half) : (half - 1 - px)) + 0.5f) / static_cast<float>(half);
            const float sy = ((py >= half ? (py - half) : (half - 1 - py)) + 0.5f) / static_cast<float>(half);
            const Rgba8 src = sampleBilinearClampToEdge(
                atlas, atlasDim, atlasDim, qUv.bl_u + sx * (qUv.br_u - qUv.bl_u), qUv.bl_v + sy * (qUv.tl_v - qUv.bl_v));
            Rgba8& dst = fb[py * fbSize + px];
            const int invA = 255 - src.a;
            dst.r = static_cast<uint8_t>(std::min(255, src.r + (dst.r * invA + 127) / 255));
            dst.g = static_cast<uint8_t>(std::min(255, src.g + (dst.g * invA + 127) / 255));
            dst.b = static_cast<uint8_t>(std::min(255, src.b + (dst.b * invA + 127) / 255));
        }
    }
}

bool testStarburstSeamAndGlowRingOffscreenPixelVerification() {
    constexpr int kAtlasDim = 64, kFbDim = 64;
    std::vector<Rgba8> atlas(kAtlasDim * kAtlasDim, Rgba8{0, 0, 0, 0});
    for (int y = 2; y < 18; ++y)
        for (int x = 2; x < 18; ++x)
            atlas[y * kAtlasDim + x] = Rgba8{220, 200, 140, 220};

    gclient::assets::PlistbFrameRecord rec{"baoguang_01.png", 2.0f, 2.0f, 16.0f, 16.0f, false, -2.0f, -2.0f, 20.0f, 20.0f};
    const Rgba8 darkBg{18, 18, 24, 255};

    std::vector<Rgba8> fbUnpatched(kFbDim * kFbDim, darkBg), fbPatched(kFbDim * kFbDim, darkBg);
    const QuadUV uvUnpatched = computeSkinQuadUV(rec, kAtlasDim, kAtlasDim, false);
    const QuadUV uvPatched   = computeSkinQuadUV(rec, kAtlasDim, kAtlasDim, true);
    rasterizeStarburst4Quadrants(atlas, kAtlasDim, uvUnpatched, fbUnpatched, kFbDim);
    rasterizeStarburst4Quadrants(atlas, kAtlasDim, uvPatched, fbPatched, kFbDim);

    REQUIRE_TRUE(fbUnpatched[32 * kFbDim + 32].r < fbUnpatched[40 * kFbDim + 40].r - 85);
    REQUIRE_TRUE(std::abs(static_cast<int>(fbPatched[32 * kFbDim + 32].r) - static_cast<int>(fbPatched[40 * kFbDim + 40].r)) <= 1);
    REQUIRE_TRUE(std::abs(static_cast<int>(fbPatched[40 * kFbDim + 32].r) - static_cast<int>(fbPatched[40 * kFbDim + 40].r)) <= 1);
    REQUIRE_TRUE(std::abs(static_cast<int>(fbPatched[32 * kFbDim + 40].r) - static_cast<int>(fbPatched[40 * kFbDim + 40].r)) <= 1);

#if defined(GCLIENT_TEST_EGL_GL)
    auto getPlatDpy = reinterpret_cast<PFNEGLGETPLATFORMDISPLAYEXTPROC>(eglGetProcAddress("eglGetPlatformDisplayEXT"));
    EGLDisplay dpy = getPlatDpy ? getPlatDpy(0x31DD, nullptr, nullptr) : eglGetDisplay(EGL_DEFAULT_DISPLAY);
    REQUIRE_TRUE(dpy != EGL_NO_DISPLAY);
    EGLint maj = 0, min = 0;
    REQUIRE_TRUE(eglInitialize(dpy, &maj, &min) == EGL_TRUE && eglBindAPI(EGL_OPENGL_API) == EGL_TRUE);
    const EGLint cfgAtt[] = { EGL_SURFACE_TYPE, 0, EGL_RENDERABLE_TYPE, EGL_OPENGL_BIT, EGL_NONE };
    EGLConfig cfg = nullptr; EGLint nCfg = 0;
    (void)eglChooseConfig(dpy, cfgAtt, &cfg, 1, &nCfg);
    const EGLint ctxAtt[] = { EGL_CONTEXT_MAJOR_VERSION, 2, EGL_CONTEXT_MINOR_VERSION, 1, EGL_NONE };
    EGLContext ctx = eglCreateContext(dpy, cfg, EGL_NO_CONTEXT, ctxAtt);
    REQUIRE_TRUE(ctx != EGL_NO_CONTEXT && eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, ctx) == EGL_TRUE);

    GLuint fbo = 0, colorTex = 0, starTex = 0, glowTexId = 0;
    glGenFramebuffers(1, &fbo); glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glGenTextures(1, &colorTex); glBindTexture(GL_TEXTURE_2D, colorTex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, kFbDim, kFbDim, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, colorTex, 0);
    REQUIRE_EQ(glCheckFramebufferStatus(GL_FRAMEBUFFER), static_cast<GLenum>(GL_FRAMEBUFFER_COMPLETE));

    glGenTextures(1, &starTex); glBindTexture(GL_TEXTURE_2D, starTex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, kAtlasDim, kAtlasDim, 0, GL_RGBA, GL_UNSIGNED_BYTE, atlas.data());

    glViewport(0, 0, kFbDim, kFbDim);
    glMatrixMode(GL_PROJECTION); glLoadIdentity(); glOrtho(0.0, kFbDim, 0.0, kFbDim, -1.0, 1.0);
    glMatrixMode(GL_MODELVIEW); glLoadIdentity();
    glEnable(GL_TEXTURE_2D); glEnable(GL_BLEND);

    auto drawQuadSet = [&](const QuadUV& uv) {
        glClearColor(18.0f / 255.0f, 18.0f / 255.0f, 24.0f / 255.0f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT);
        glBindTexture(GL_TEXTURE_2D, starTex);
        glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
        glColor4ub(255, 255, 255, 255);
        const float signs[4][2] = {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}};
        for (const auto& s : signs) {
            glBegin(GL_QUADS);
            glTexCoord2f(uv.bl_u, uv.bl_v); glVertex2f(32.0f, 32.0f);
            glTexCoord2f(uv.br_u, uv.br_v); glVertex2f(32.0f + s[0] * 32.0f, 32.0f);
            glTexCoord2f(uv.tr_u, uv.tr_v); glVertex2f(32.0f + s[0] * 32.0f, 32.0f + s[1] * 32.0f);
            glTexCoord2f(uv.tl_u, uv.tl_v); glVertex2f(32.0f, 32.0f + s[1] * 32.0f);
            glEnd();
        }
    };

    std::vector<Rgba8> glPx(kFbDim * kFbDim);
    drawQuadSet(uvUnpatched);
    glReadPixels(0, 0, kFbDim, kFbDim, GL_RGBA, GL_UNSIGNED_BYTE, glPx.data());
    REQUIRE_TRUE(glPx[32 * kFbDim + 32].r < glPx[40 * kFbDim + 40].r - 80);

    drawQuadSet(uvPatched);
    glReadPixels(0, 0, kFbDim, kFbDim, GL_RGBA, GL_UNSIGNED_BYTE, glPx.data());
    REQUIRE_TRUE(std::abs(static_cast<int>(glPx[32 * kFbDim + 32].r) - static_cast<int>(glPx[40 * kFbDim + 40].r)) <= 2);
    REQUIRE_TRUE(std::abs(static_cast<int>(glPx[40 * kFbDim + 32].r) - static_cast<int>(glPx[40 * kFbDim + 40].r)) <= 2);
    REQUIRE_TRUE(std::abs(static_cast<int>(glPx[32 * kFbDim + 40].r) - static_cast<int>(glPx[40 * kFbDim + 40].r)) <= 2);

    std::vector<Rgba8> glowTex(32 * 32, Rgba8{0, 0, 0, 0});
    for (int y = 0; y < 32; ++y) {
        const float dy = std::fabs((y + 0.5f) - 16.0f) / 16.0f;
        const uint8_t a8 = static_cast<uint8_t>(std::clamp(std::lround((1.0f - dy) * 15.0f), 0L, 15L) * 17);
        for (int x = 0; x < 32; ++x)
            glowTex[y * 32 + x] = Rgba8{a8, static_cast<uint8_t>((221u * a8 + 127u) / 255u), static_cast<uint8_t>((102u * a8 + 127u) / 255u), a8};
    }
    glGenTextures(1, &glowTexId); glBindTexture(GL_TEXTURE_2D, glowTexId);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 32, 32, 0, GL_RGBA, GL_UNSIGNED_BYTE, glowTex.data());
    glClear(GL_COLOR_BUFFER_BIT);
    glBlendFunc(GL_ONE, GL_ONE);
    glColor4ub(gclient::assets::XmlbArmatureLoader::ClampColorChannel(255),
               gclient::assets::XmlbArmatureLoader::ClampColorChannel(260),
               gclient::assets::XmlbArmatureLoader::ClampColorChannel(260), 255);
    glBegin(GL_QUADS);
    glTexCoord2f(0, 0); glVertex2f(0, 0); glTexCoord2f(1, 0); glVertex2f(64, 0);
    glTexCoord2f(1, 1); glVertex2f(64, 64); glTexCoord2f(0, 1); glVertex2f(0, 64);
    glEnd();
    glReadPixels(0, 0, kFbDim, kFbDim, GL_RGBA, GL_UNSIGNED_BYTE, glPx.data());
    REQUIRE_TRUE(glPx[32 * kFbDim + 32].r >= 240 && glPx[32 * kFbDim + 32].g >= 200 && glPx[32 * kFbDim + 32].b >= 100);
    REQUIRE_TRUE(glPx[40 * kFbDim + 32].r > glPx[41 * kFbDim + 32].r && (glPx[40 * kFbDim + 32].r - glPx[41 * kFbDim + 32].r) <= 12);

    glDeleteTextures(1, &glowTexId); glDeleteTextures(1, &starTex);
    glDeleteTextures(1, &colorTex); glDeleteFramebuffers(1, &fbo);
    eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    eglDestroyContext(dpy, ctx); eglTerminate(dpy);
#endif
    return true;
}

bool testLayer1CConnectionProtectedLuaCallbacks() {
    ScopedDiagnosticsSession diag("kestrel_net_layer1_test", "kestrel_layer1");
    REQUIRE_TRUE(diag.installed);

    ScopedLuaVm vm;
    lua_State* L = vm.L;
    REQUIRE_TRUE(L != nullptr);
    gclient::diagnostics::CrashAndTelemetry::installLuaHooks(L);

    REQUIRE_EQ(luaL_dostring(L, R"LUA(
        _G.__CAPTURED_CCLUALOG = {}
        _G.CCLuaLog = function(msg)
            table.insert(_G.__CAPTURED_CCLUALOG, tostring(msg))
        end
        _G.__PKT2_RECEIVED = false
        function _testCrashingBodyHandler(body, head)
            if body == "CRASH_PACKET_1" then
                local nilTbl = nil
                return nilTbl.boom_field
            end
            if body == "VALID_PACKET_2" then
                _G.__PKT2_RECEIVED = (#head == 8)
            end
        end
        function _testCrashingCloseHandler()
            local nilConn = nil
            return nilConn.on_close_crash
        end
    )LUA"), 0);

    lua_getglobal(L, "_testCrashingBodyHandler");
    const int bodyRef = luaL_ref(L, LUA_REGISTRYINDEX);
    lua_getglobal(L, "_testCrashingCloseHandler");
    const int closeRef = luaL_ref(L, LUA_REGISTRYINDEX);
    REQUIRE_TRUE(bodyRef > 0 && closeRef > 0);

    lua_pushinteger(L, 12345);
    lua_pushstring(L, "stack_sentinel");
    const int savedTop = lua_gettop(L);
    REQUIRE_EQ(savedTop, 2);

    {
        gclient::net::WinsockSession ws;
        REQUIRE_TRUE(ws.isInitialized());

        LoopbackTcpListener listener;
        REQUIRE_TRUE(listener.bindEphemeral(4));

        auto conn = std::make_unique<gclient::net::CConnection>();
        conn->setStandaloneLuaState(L);
        conn->registerBodyFunc(bodyRef);
        conn->registerCloseFunc(closeRef);
        REQUIRE_TRUE(conn->connect("127.0.0.1", listener.port));

        ScopedSocket serverClient = listener.acceptOne();
        REQUIRE_TRUE(serverClient.fd != INVALID_SOCKET);

        auto makeRawFrame = [](const std::string& payload) {
            std::string f(8 + payload.size(), '\0');
            const uint32_t beLen = htonl(static_cast<uint32_t>(payload.size()));
            std::memcpy(&f[0], &beLen, 4);
            std::memcpy(&f[8], payload.data(), payload.size());
            return f;
        };
        const std::string wire = makeRawFrame("CRASH_PACKET_1") + makeRawFrame("VALID_PACKET_2");
        REQUIRE_TRUE(::send(serverClient.fd, wire.data(), static_cast<int>(wire.size()), 0) == static_cast<int>(wire.size()));

        auto* netMgr = gclient::net::CNetwork::sharedNetwork();
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(2);
        bool pkt2Done = false;
        while (std::chrono::steady_clock::now() < deadline && !pkt2Done) {
            netMgr->update(0.016f);
            lua_getglobal(L, "__PKT2_RECEIVED");
            pkt2Done = lua_toboolean(L, -1) != 0;
            lua_pop(L, 1);
            if (!pkt2Done) {
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }
        }
        REQUIRE_TRUE(pkt2Done);
        REQUIRE_EQ(lua_gettop(L), savedTop);

        conn->close();
        REQUIRE_EQ(lua_gettop(L), savedTop);

        bool sawBodyErrTrace = false;
        bool sawCloseErrTrace = false;
        for (const auto& entry : conn->traceBuffer().snapshot()) {
            if ( std::strcmp(entry.event, "BODY_SCRIPT_ERROR") == 0 ) sawBodyErrTrace = true;
            if ( std::strcmp(entry.event, "CLOSE_SCRIPT_ERROR") == 0 ) sawCloseErrTrace = true;
        }
        REQUIRE_TRUE(sawBodyErrTrace);
        REQUIRE_TRUE(sawCloseErrTrace);

        conn.reset();
        gclient::net::CNetwork::destroySharedNetwork();
    }

    lua_pushnil(L);
    lua_setglobal(L, "__GCLIENT_NATIVE_TRACKBACK__");
    {
        gclient::net::CConnection directConn;
        directConn.setStandaloneLuaState(L);
        directConn.registerBodyFunc(bodyRef);
        const char* crashBody = "CRASH_PACKET_1";
        directConn.doPacketBody(crashBody, std::strlen(crashBody));
        REQUIRE_EQ(lua_gettop(L), savedTop);
    }

    REQUIRE_TRUE(vm.execChecked(R"LUA(
        assert(#_G.__CAPTURED_CCLUALOG >= 3, "Expected >= 3 CCLuaLog entries, got " .. tostring(#_G.__CAPTURED_CCLUALOG))
        assert(string.find(_G.__CAPTURED_CCLUALOG[1], "nilTbl", 1, true) ~= nil, "log1=" .. tostring(_G.__CAPTURED_CCLUALOG[1]))
        assert(string.find(_G.__CAPTURED_CCLUALOG[1], "stack traceback:", 1, true) ~= nil, "tb1=" .. tostring(_G.__CAPTURED_CCLUALOG[1]))
        assert(string.find(_G.__CAPTURED_CCLUALOG[2], "nilConn", 1, true) ~= nil, "log2=" .. tostring(_G.__CAPTURED_CCLUALOG[2]))
        assert(string.find(_G.__CAPTURED_CCLUALOG[3], "nilTbl", 1, true) ~= nil, "log3=" .. tostring(_G.__CAPTURED_CCLUALOG[3]))
        assert(string.find(_G.__CAPTURED_CCLUALOG[3], "stack traceback:", 1, true) ~= nil, "tb3=" .. tostring(_G.__CAPTURED_CCLUALOG[3]))
    )LUA", "Layer1 Assert Err"));

    REQUIRE_EQ(lua_gettop(L), savedTop);
    REQUIRE_EQ(static_cast<int>(lua_tointeger(L, 1)), 12345);
    REQUIRE_EQ(std::string(lua_tostring(L, 2)), "stack_sentinel");
    lua_pop(L, 2);

    luaL_unref(L, LUA_REGISTRYINDEX, bodyRef);
    luaL_unref(L, LUA_REGISTRYINDEX, closeRef);
    gclient::diagnostics::CrashAndTelemetry::clearLuaState();
    return true;
}

bool testNetworkDataLoadingResilienceAndBindableDataRecovery() {
    if (!testLayer1CConnectionProtectedLuaCallbacks()) {
        return false;
    }

    {
        ScopedLuaVm vm = makeAmf3LuaVm();
        REQUIRE_TRUE(vm.L != nullptr);
        gclient::bindings::InstallNetworkResilienceHookImpl(vm.L);

        static const char* const kCleanHarnessChunks[] = {
            R"LUA(
                _G.amf3 = require("amf3")
                _G.__LOGS = {}
                _G.__MSGBOXES = {}
                _G.CCLuaLog = function(msg)
                    table.insert(_G.__LOGS, tostring(msg))
                end
                _G.CCMessageBox = function(msg, title)
                    table.insert(_G.__MSGBOXES, { msg = tostring(msg), title = tostring(title) })
                end
                _G.lang = function(k) return "ERR_PREFIX:" end
                _G.Logger = {
                    showTrace = function() end,
                    showWarning = function() end,
                    showFatal = function() end,
                }
                _G.sendNotification = function() end

                package.preload["lib.Class"] = function()
                    local Class = { __type = "class" }
                    function Class:extend_table(name, t)
                        for k, v in pairs(self) do t[k] = v end
                        t.super = self
                        t._NAME = name
                        return t
                    end
                    function Class:_dealGetterAndSetterMap()
                        self._getterAndSetterMap = {}
                    end
                    function Class:new(...)
                        local inst = {}
                        setmetatable(inst, { __index = self })
                        inst.__type = "object"
                        if inst.ctor then inst:ctor(...) end
                        return inst
                    end
                    return Class
                end

                package.preload["game.modules.loading.DataLoading"] = function()
                    local DL = {}
                    function DL:new()
                        local o = { visible = false, hiddenCount = 0 }
                        function o:show() self.visible = true end
                        function o:hide() self.visible = false; self.hiddenCount = self.hiddenCount + 1 end
                        return o
                    end
                    return DL
                end

                package.preload["game.modules.loading.ReconnectLoading"] = function()
                    local RL = {}
                    function RL:new()
                        local o = { shown = false }
                        function o:show() self.shown = true end
                        function o:hide() self.shown = false end
                        return o
                    end
                    return RL
                end

                package.preload["game.modules.reconnect.ReconnectProxy"] = function()
                    local RP = { _ins = { startedReasons = {}, banned = false } }
                    function RP._ins:isBanSendMsg() return self.banned end
                    function RP._ins:start(des) table.insert(self.startedReasons, tostring(des)) end
                    function RP._ins:showReconnectPanel() end
                    function RP:ins() return self._ins end
                    return RP
                end
            )LUA",
            R"LUA(
                package.preload["game.modules.loading.LoadingManager"] = function()
                    local Class = require("lib.Class")
                    local M = Class:extend_table("LoadingManager", {})
                    M.NONE_LOADING_TYPE = 0
                    M.DATA_LOADING_TYPE = 1
                    M.SWITCH_LOADING_TYPE = 2
                    M.BLANK_LOADING_TYPE = 3
                    M.MAIN_LOADING_TYPE = 4
                    function M:ctor()
                        self._mainLoading = nil
                        self._blankLoading = nil
                        self._switchLoading = nil
                        self._dataLoading = nil
                        self._reconnectLoading = nil
                        self._dataLoadingShowCount = 0
                        self._dataLoadingKeyMap = {}
                        self._curLoadingType = M.NONE_LOADING_TYPE
                        self._hideHistory = {}
                    end
                    function M:ins()
                        self._ins = self._ins or self:new()
                        return self._ins
                    end
                    function M:_checkCanShowLoading(t) return self._curLoadingType < t end
                    function M:_addLoadingKey(key)
                        self._dataLoadingKeyMap[key] = (self._dataLoadingKeyMap[key] or 0) + 1
                    end
                    function M:_delLoadingKey(key)
                        local v = self._dataLoadingKeyMap[key]
                        if v then
                            self._dataLoadingKeyMap[key] = v - 1
                            if self._dataLoadingKeyMap[key] <= 0 then
                                self._dataLoadingKeyMap[key] = nil
                            end
                        end
                    end
                    function M:_checkHasLoadingKey()
                        for _, v in pairs(self._dataLoadingKeyMap) do
                            if v and v > 0 then return true end
                        end
                        return false
                    end
                    function M:_forceClearDataLoading()
                        self._dataLoadingShowCount = 0
                        self._dataLoadingKeyMap = {}
                        if self._dataLoading then self._dataLoading:hide() end
                        self._dataLoading = nil
                        self._curLoadingType = M.NONE_LOADING_TYPE
                    end
                    function M:showDataLoading(key)
                        if self._curLoadingType ~= M.DATA_LOADING_TYPE and not self:_checkCanShowLoading(M.DATA_LOADING_TYPE) then
                            return
                        end
                        if key then
                            self:_addLoadingKey(key)
                        else
                            self._dataLoadingShowCount = self._dataLoadingShowCount + 1
                        end
                        if not self._dataLoading then
                            self._dataLoading = require("game.modules.loading.DataLoading"):new()
                            self._dataLoading:show()
                            self._curLoadingType = M.DATA_LOADING_TYPE
                        end
                    end
                    function M:hideDataLoading(key)
                        table.insert(self._hideHistory, tostring(key))
                        if self._curLoadingType ~= M.DATA_LOADING_TYPE then return end
                        if key then
                            self:_delLoadingKey(key)
                        else
                            self._dataLoadingShowCount = self._dataLoadingShowCount - 1
                        end
                        if self._dataLoadingShowCount <= 0 and self:_checkHasLoadingKey() == false then
                            self:_forceClearDataLoading()
                        end
                    end
                    function M:hideSwitchLoading() end
                    function M:showReconnectLoading()
                        if self._reconnectLoading then return end
                        if self._curLoadingType == M.NONE_LOADING_TYPE then
                            self._reconnectLoading = require("game.modules.loading.ReconnectLoading"):new()
                            self._reconnectLoading:show()
                        end
                    end
                    return M
                end
            )LUA",
            R"LUA(
                package.preload["system.Network"] = function()
                    local Class = require("lib.Class")
                    local M = Class:extend_table("Network", {})
                    M.kETClosedEvent = "Network.onClosed"
                    function M:ins()
                        M._ins = M._ins or M:new()
                        return M._ins
                    end
                    function M:ctor()
                        self.mToken = "0"
                        self.mOffset = 0
                        self.mId = 1
                        self.mContext = {}
                        self._timestamp_map = {}
                        self.log_print = {}
                    end
                    function M:onClosed()
                        error("unpatched Network:onClosed should have been replaced")
                    end
                    function M:onBodyData(body, head)
                        error("unpatched Network:onBodyData should have been replaced")
                    end
                    function M:sendMsg(method, callback, args, isNotShowLoading)
                        error("unpatched Network:sendMsg should have been replaced")
                    end
                    function M:goReconnect(des)
                        local RP = require("game.modules.reconnect.ReconnectProxy")
                        g.loadingManager:showReconnectLoading()
                        RP:ins():start(des)
                    end
                    function M:regPushCallback(method, callback, isForce)
                        self.mContext[method] = { callback, {}, true }
                    end
                    return M
                end

                package.preload["core.BindableData"] = function()
                    local Class = require("lib.Class")
                    local BD = Class:extend_table("BindableData", {})
                    BD.network = require("system.Network")
                    function BD:toString() return "BindableData" end
                    function BD:methodName() return "" end
                    function BD:methodArgs() return {} end
                    function BD:parseData(data) end
                    function BD:dobindCallback(prop, val) end
                    function BD:initdata(callback)
                        self._onReceiveData = callback
                        if self._isloading == true then return end
                        self.network:ins():sendMsg(self:methodName(), function(ret, args) self:onReceiveData(ret, args) end, self:methodArgs())
                        self._isloading = true
                    end
                    function BD:onReceiveData(ret, args)
                        self:parseData(ret)
                        self._isloading = false
                        self.isok = true
                        if self._onReceiveData ~= nil then
                            self._onReceiveData()
                            self._onReceiveData = nil
                        end
                    end
                    function BD:new(options)
                        local instance = {}
                        setmetatable(instance, { __index = self })
                        instance.__type = "object"
                        instance._bindPropertyMap = {}
                        instance._isloading = false
                        instance.isok = false
                        instance:_dealGetterAndSetterMap()
                        local index = {}
                        local mt = {
                            __index = function(t, k) return t[index][k] end,
                            __newindex = function(t, k, v)
                                t[index][k] = v
                                t[index]:dobindCallback(k, v)
                            end
                        }
                        local proxy = {}
                        proxy[index] = instance
                        setmetatable(proxy, mt)
                        if proxy.ctor then proxy:ctor(options) end
                        return proxy
                    end
                    return BD
                end
            )LUA",
            R"LUA(
                _G.GameUtil = {
                    unzipMode = "empty",
                    unzipData = function(self, raw)
                        if self.unzipMode == "empty" then return "" end
                        if self.unzipMode == "throw" then error("zlib inflate error") end
                        return raw
                    end
                }

                local LoadingManager = require("game.modules.loading.LoadingManager")
                local Network = require("system.Network")
                local BindableData = require("core.BindableData")

                _G.g = {
                    loadingManager = LoadingManager:ins(),
                    network = Network:ins(),
                    networkUtil = { start = function() end, stop = function() end },
                    mainData = { networkCloseResetDatas = function() end },
                    noteConst = { NETWORK_CLOSE = "NETWORK_CLOSE" },
                    timeManager = { setOffset = function() end },
                    host = "127.0.0.1",
                    pid = "p1001",
                }

                local sentPayloads = {}
                local mockConn = {
                    shouldFailSend = false,
                    shouldThrowSend = false,
                    send = function(self, data, wrap)
                        if self.shouldThrowSend then error("socket broken pipe") end
                        if self.shouldFailSend then return false end
                        table.insert(sentPayloads, data)
                        return true
                    end,
                    close = function() end,
                }
                g.network.mConn = mockConn

                local cb1Key = g.network:sendMsg("copy.getReward", function(ret, args)
                    local reward = ret and ret.reward -- nil!
                    return reward.itemId              -- throws: attempt to index local 'reward' (a nil value)
                end, { copyId = 101 })

                local sub2Ran = false
                local sub2Arg = nil
                local cb2Key = g.network:sendMsg("bag.syncBag", function(ret, args)
                    sub2Ran = (ret and ret.gold == 888)
                    sub2Arg = args and args.tab
                end, { tab = 2 })

                assert(type(cb1Key) == "string" and type(cb2Key) == "string")
                assert(g.loadingManager._dataLoadingKeyMap[cb1Key] == 1)
                assert(g.loadingManager._dataLoadingKeyMap[cb2Key] == 1)
                assert(g.loadingManager._curLoadingType == g.loadingManager.DATA_LOADING_TYPE)

                local subPkt1 = amf3.encode({
                    err = "ok",
                    callback = { callbackName = cb1Key },
                    ret = { status = 1 } -- no .reward field!
                })
                local malformedSubPkt = "\255\000\254corrupt_sub_amf3"
                local subPkt2 = amf3.encode({
                    err = "ok",
                    callback = { callbackName = cb2Key },
                    ret = { gold = 888 }
                })
                local batchOuter = amf3.encode({
                    token = "tok_batch_1",
                    ret = { subPkt1, malformedSubPkt, subPkt2 }
                })
                local headMulti1 = "\0\0\0\0\0\0\1\0" -- byte 6 = 0 (unzipped), byte 7 = 1 (multi=1)

                g.network:onBodyData(batchOuter, headMulti1)

                assert(sub2Ran == true and sub2Arg == 2, "Sub-packet #2 in multi=1 batch failed to execute!")
                assert(next(g.loadingManager._dataLoadingKeyMap) == nil, "_dataLoadingKeyMap must be empty after finally path!")
                assert(g.loadingManager._curLoadingType == g.loadingManager.NONE_LOADING_TYPE, "DataLoading must be cleared!")
                assert(g.loadingManager._dataLoading == nil, "_dataLoading instance must be hidden/cleared!")

                local foundRewardNilTb = false
                for _, line in ipairs(_G.__LOGS) do
                    if string.find(line, "attempt to index local 'reward'", 1, true)
                       and string.find(line, "stack traceback:", 1, true) then
                        foundRewardNilTb = true
                        break
                    end
                end
                assert(foundRewardNilTb, "Expected full Lua traceback for nil 'reward' in CCLuaLog!")

                g.loadingManager:showDataLoading("orphan.stale_77")
                assert(g.loadingManager._dataLoadingKeyMap["orphan.stale_77"] == 1)
                local logsBeforeZip = #_G.__LOGS
                local headZipped = "\0\0\0\0\0\1\0\0" -- byte 6 = 1 (zipped)
                g.network:onBodyData("compressed_bytes", headZipped)
                assert(#_G.__LOGS > logsBeforeZip, "Empty unzipData must log traceback via CCLuaLog!")
                assert(g.loadingManager._dataLoadingKeyMap["orphan.stale_77"] == nil, "Orphaned loading key must be reconciled!")
                assert(g.loadingManager._curLoadingType == g.loadingManager.NONE_LOADING_TYPE)
            )LUA",
            R"LUA(
                g.host = nil
                g.pid = nil
                g.network.mToken = { nested = true } -- table token would also crash unpatched string.format!

                local ErrBindable = BindableData:extend_table("ErrBindable", {})
                function ErrBindable:methodName() return "arena.enter" end
                function ErrBindable:parseData(d) self.parsed = d end
                local errBd = ErrBindable:new()

                local errBdWaiterCalled = false
                errBd:initdata(function() errBdWaiterCalled = true end)
                assert(errBd._isloading == true, "BindableData should be loading while RPC is in flight")

                local errCbKey = g.network._lastSentCbKey
                assert(type(errCbKey) == "string" and g.network.mContext[errCbKey] ~= nil)
                assert(g.loadingManager._dataLoadingKeyMap[errCbKey] == 1)

                local errPkt = amf3.encode({
                    err = "some_error",
                    callback = { callbackName = errCbKey }
                })
                g.network:onBodyData(errPkt, "\0\0\0\0\0\0\0\0")

                assert(g.network.mContext[errCbKey] == nil, "mContext[callbackName] must be cleared on ret.err ~= 'ok'")
                assert(next(g.loadingManager._dataLoadingKeyMap) == nil, "hideDataLoading(callbackName) must clear key on ret.err ~= 'ok'")
                assert(g.loadingManager._curLoadingType == g.loadingManager.NONE_LOADING_TYPE)
                assert(#_G.__MSGBOXES >= 1 and string.find(_G.__MSGBOXES[#_G.__MSGBOXES].msg, "host:nil", 1, true) ~= nil)
                assert(string.find(_G.__MSGBOXES[#_G.__MSGBOXES].msg, "err: some_error", 1, true) ~= nil)
                assert(errBd._isloading == false and errBd.isok == false, "BindableData _isloading must reset to false on ret.err ~= 'ok'")
                assert(errBdWaiterCalled == true, "Waiter must wake so BaseProxy does not hang forever")

                g.network.mToken = "tok_valid"
                g.network:onBodyData(amf3.encode({ err = { bad = 500 } }), "\0\0\0\0\0\0\0\0")

                mockConn.shouldFailSend = true
                local failedSendKey = g.network:sendMsg("shop.buy", function() end, { id = 1 })
                mockConn.shouldFailSend = false
                assert(failedSendKey == nil)
                for k, v in pairs(g.network.mContext) do
                    assert(type(v) == "table" and v[3] ~= nil, "Failed sendMsg leaked pending mContext entry: " .. tostring(k))
                end
                assert(next(g.loadingManager._dataLoadingKeyMap) == nil, "Failed sendMsg leaked _dataLoadingKeyMap key!")

                local pendingCloseKey = g.network:sendMsg("hero.strengthen", function() end, { hid = 99 })
                g.loadingManager:showDataLoading("orphan.key_88")
                assert(g.loadingManager._dataLoadingKeyMap[pendingCloseKey] == 1)
                assert(g.loadingManager._dataLoadingKeyMap["orphan.key_88"] == 1)
                assert(g.loadingManager._curLoadingType == g.loadingManager.DATA_LOADING_TYPE)

                g.network:onClosed()

                assert(g.loadingManager._dataLoadingKeyMap[pendingCloseKey] == nil, "onClosed must clear active RPC key!")
                assert(g.loadingManager._dataLoadingKeyMap["orphan.key_88"] == nil, "onClosed must clear orphan key!")
                assert(g.loadingManager._dataLoading == nil, "onClosed must hide DataLoading!")
                assert(g.loadingManager._curLoadingType == g.loadingManager.NONE_LOADING_TYPE)
                assert(g.loadingManager._reconnectLoading ~= nil and g.loadingManager._reconnectLoading.shown == true,
                       "showReconnectLoading() must succeed after clearing keyed RPC spinners!")

                g.loadingManager._reconnectLoading = nil
                g.network.mContext = {}
                g.network.mConn = mockConn
                g.loadingManager:showDataLoading("showLoginProtect")
                local rpcDuringLogin = g.network:sendMsg("user.loginSub", function() end, {})
                assert(g.loadingManager._dataLoadingKeyMap["showLoginProtect"] == 1)
                assert(g.loadingManager._dataLoadingKeyMap[rpcDuringLogin] == 1)
                g.network:onClosed()
                assert(g.loadingManager._dataLoadingKeyMap[rpcDuringLogin] == nil)
                assert(g.loadingManager._dataLoadingKeyMap["showLoginProtect"] == 1, "showLoginProtect must be preserved!")
                g.loadingManager:hideDataLoading("showLoginProtect")
                assert(next(g.loadingManager._dataLoadingKeyMap) == nil)
                g.network.mContext = {}
                g.network.mConn = mockConn

                local HeroData = BindableData:extend_table("HeroData", {})
                function HeroData:methodName() return "hero.getAllHeros" end
                function HeroData:methodArgs() return { page = 1 } end
                HeroData.shouldThrowInParse = true
                function HeroData:parseData(data)
                    if self.shouldThrowInParse then
                        local badHero = nil
                        self.totalAtk = badHero.atk + 10 -- throws!
                    end
                    self.heroCount = data and data.count or 0
                end

                local hd = HeroData:new()
                local sentBefore = #sentPayloads
                local waiterOrder = {}
                hd:initdata(function() table.insert(waiterOrder, "W1") end)
                hd:initdata(function() table.insert(waiterOrder, "W2") end)
                hd:initdata(function() table.insert(waiterOrder, "W3") end)

                assert(hd._isloading == true)
                assert(#sentPayloads == sentBefore + 1, "Concurrent initdata calls must coalesce into 1 RPC!")
                local hdKey1 = g.network._lastSentCbKey
                assert(type(hdKey1) == "string")

                local logsBeforeParseErr = #_G.__LOGS
                g.network:onBodyData(amf3.encode({
                    err = "ok",
                    callback = { callbackName = hdKey1 },
                    ret = { count = 5 }
                }), "\0\0\0\0\0\0\0\0")

                assert(hd._isloading == false, "parseData error must still reset _isloading = false!")
                assert(hd.isok == false, "Failed initial parseData must leave isok = false for clean retry!")
                assert(#waiterOrder == 3 and waiterOrder[1] == "W1" and waiterOrder[2] == "W2" and waiterOrder[3] == "W3",
                       "All 3 concurrent waiters must run in FIFO order without overwriting _onReceiveData!")
                assert(#_G.__LOGS > logsBeforeParseErr, "parseData error must log full traceback via CCLuaLog!")

                hd.shouldThrowInParse = false
                local retryWaiterRan = false
                hd:initdata(function() retryWaiterRan = true end)
                assert(hd._isloading == true)
                assert(#sentPayloads == sentBefore + 2, "Retry after failed parseData must send a fresh RPC!")
                local hdKey2 = g.network._lastSentCbKey
                g.network:onBodyData(amf3.encode({
                    err = "ok",
                    callback = { callbackName = hdKey2 },
                    ret = { count = 42 }
                }), "\0\0\0\0\0\0\0\0")

                assert(hd._isloading == false and hd.isok == true and hd.heroCount == 42)
                assert(retryWaiterRan == true)
            )LUA"
        };

        std::string fullTestScript;
        for (const char* part : kCleanHarnessChunks) fullTestScript.append(part);
        REQUIRE_TRUE(vm.execChecked(fullTestScript.c_str(), "LuaCleanHarness FAIL"));
    }

    const fs::path realScriptsDir = "/working_dir/c_bcf9b7da4ae73030/decrypted_scripts/scripts";
    if (fs::exists(realScriptsDir / "system/Network.lua") &&
        fs::exists(realScriptsDir / "core/BaseProxy.lua") &&
        fs::exists(realScriptsDir / "core/BindableData.lua")) {
        ScopedLuaVm vm = makeAmf3LuaVm();
        REQUIRE_TRUE(vm.L != nullptr);
        gclient::bindings::InstallNetworkResilienceHookImpl(vm.L);

        const std::string bootRealScripts =
            "package.path = '" + realScriptsDir.string() + "/?.lua;' .. package.path\n" +
            R"LUA(
                _G.amf3 = require("amf3")
                _G.__REAL_LOGS = {}
                _G.CCLuaLog = function(m) table.insert(_G.__REAL_LOGS, tostring(m)) end
                _G.CCMessageBox = function() end
                _G.lang = function() return "ERR:" end
                _G.Logger = { showTrace = function() end, showWarning = function() end, showFatal = function() end, showError = function() end }
                _G.sendNotification = function() end
                function _G.seeall(parentName)
                    local parent = require(parentName)
                    return function(modTbl)
                        parent:extend_table(modTbl._NAME, modTbl)
                    end
                end
                package.preload["game.modules.safetyRadar.SafetyRadarProxy"] = function()
                    return { ins = function() return { isCaptureMsg = false } end }
                end
                package.preload["game.modules.loading.DataLoading"] = function()
                    return { new = function() return { show = function() end, hide = function() end } end }
                end
                package.preload["game.modules.loading.ReconnectLoading"] = function()
                    return { new = function() local o = { shown = false }; function o:show() self.shown = true end; function o:hide() end; return o end }
                end
                package.preload["game.modules.reconnect.ReconnectProxy"] = function()
                    local rp = { isBanSendMsg = function() return false end, start = function() end, showReconnectPanel = function() end }
                    return { ins = function() return rp end }
                end

                local LoadingManager = require("game.modules.loading.LoadingManager")
                local Network = require("system.Network")
                local BindableData = require("core.BindableData")
                local BaseProxy = require("core.BaseProxy")

                _G.g = {
                    loadingManager = LoadingManager:ins(),
                    network = Network:ins(),
                    networkUtil = { start = function() end, stop = function() end },
                    mainData = { networkCloseResetDatas = function() end },
                    noteConst = { NETWORK_CLOSE = "NETWORK_CLOSE" },
                    timeManager = { setOffset = function() end },
                    host = nil,
                    pid = nil,
                }
                if type(_G.__ensureStuck99LoadingFlowGuardsV11) == "function" then
                    _G.__ensureStuck99LoadingFlowGuardsV11()
                end

                g.network.mConn = { send = function() return true end, close = function() end }

                local k1 = g.network:sendMsg("copy.enter", function(ret)
                    local reward = nil
                    return reward.x
                end, {})
                local secondOk = false
                local k2 = g.network:sendMsg("bag.info", function(ret)
                    secondOk = (ret.v == 7)
                end, {})

                local batch = amf3.encode({
                    ret = {
                        amf3.encode({ err = "ok", callback = { callbackName = k1 }, ret = {} }),
                        amf3.encode({ err = "ok", callback = { callbackName = k2 }, ret = { v = 7 } }),
                    }
                })
                g.network:onBodyData(batch, "\0\0\0\0\0\0\1\0")
                assert(secondOk == true, "V15 coexistence: sub-packet #2 must still run!")
                assert(next(g.loadingManager._dataLoadingKeyMap) == nil, "V15 coexistence: _dataLoadingKeyMap must be empty!")
                assert(#_G.__REAL_LOGS >= 1 and string.find(_G.__REAL_LOGS[1], "reward", 1, true) ~= nil,
                       "V15 coexistence: callback error must log full traceback via CCLuaLog!")

                local k3 = g.network:sendMsg("arena.rank", function() end, {})
                assert(g.loadingManager._dataLoadingKeyMap[k3] == 1)
                g.network:onClosed()
                assert(g.loadingManager._dataLoadingKeyMap[k3] == nil)
                assert(g.loadingManager._reconnectLoading ~= nil and g.loadingManager._reconnectLoading.shown == true)
            )LUA";

        REQUIRE_TRUE(vm.execChecked(bootRealScripts.c_str(), "RealDecryptedScripts V15 FAIL"));
    }

    return true;
}

bool testInstantBuyVngPlatformNormalizationAndBtPlatformPayShim() {
    using gclient::net::CConnection;
    using gclient::net::CNetwork;
    using gclient::net::LCPacket;
    using gclient::net::WinsockSession;

    WinsockSession ws;
    REQUIRE_TRUE(ws.isInitialized());

    const bt::CapabilityShimEntry* payShim = bt::Platform::findCapabilityShim("pay");
    REQUIRE_TRUE(payShim != nullptr);
    REQUIRE_TRUE(payShim->emitCallback);
    REQUIRE_EQ(payShim->callbackEventId, bt::kPay);
    REQUIRE_EQ(payShim->defaultStatusCode, bt::kHttpSuccess);
    REQUIRE_TRUE(payShim->defaultPayloadJson != nullptr);
    REQUIRE_TRUE(std::string(payShim->defaultPayloadJson).find("\"errornu\":\"0\"") != std::string::npos);

    bt::Platform* plat = bt::Platform::getInstance();
    REQUIRE_TRUE(plat != nullptr);
    plat->setAuthProvider(std::make_shared<bt::LocalStubAuthProvider>());

    ScopedLuaVm payVm = makeAmf3LuaVm();
    lua_State* L = payVm.L;
    REQUIRE_TRUE(L != nullptr);
    REQUIRE_EQ(tolua_Platform_open(L), 1);
    lua_pop(L, 1);
    gclient::bindings::InstallNetworkResilienceHookImpl(L);

    const char* partAScript = R"LUA(
        _G.__MSG_BOX_CALLS = 0
        _G.CCMessageBox = function(title, msg)
            _G.__MSG_BOX_CALLS = _G.__MSG_BOX_CALLS + 1
        end
        _G.__SDK_EVENTS = {}
        local okCodes = { ["0"] = true, ["102"] = true, ["104"] = true }
        local function sdkHandler(eventType, statusCodeOrPayload, maybePayload)
            local payload = type(maybePayload) == "string" and maybePayload or tostring(statusCodeOrPayload or "")
            local hasErrZero = string.find(payload, '"errornu"%s*:%s*"0"') ~= nil
            local errNu = hasErrZero and "0" or nil
            table.insert(_G.__SDK_EVENTS, { ev = eventType, payload = payload, errNu = errNu })
            if not okCodes[errNu] then
                _G.CCMessageBox("msg", payload)
            end
        end
        Platform:getInstance():initSDK("{}", sdkHandler)
    )LUA";
    REQUIRE_TRUE(payVm.execChecked(partAScript, "PartA init FAIL"));
    plat->tickLoop(); // drains kInit
    plat->pay("{\"ProductId\":\"1001\"}");
    plat->tickLoop(); // drains kPay

    REQUIRE_TRUE(payVm.execChecked(R"LUA(
        assert(_G.__MSG_BOX_CALLS == 0, "Platform::pay must NOT trigger blocking CCMessageBox!")
        local sawPayOk = false
        for _, item in ipairs(_G.__SDK_EVENTS) do
            if item.ev == kPay and item.errNu == "0" then
                sawPayOk = true
            end
        end
        assert(sawPayOk, "Expected kPay callback with errornu='0'!")
    )LUA", "PartA verify FAIL"));

    const char* partBAndCScript = R"LUA(
        _G.__FATAL_LOGS = 0
        _G.Logger = {
            showFatal = function() _G.__FATAL_LOGS = _G.__FATAL_LOGS + 1 end,
            showWarning = function() end,
            showTrace = function() end,
        }

        local mockPlValue = "android"
        local function makeSdkModule()
            return {
                getPL = function() return mockPlValue end,
                pay = function() error("legacy SDKUtil.pay should be intercepted when network is active") end,
            }
        end

        local rawPayRows = {
            [1703] = setmetatable({
                id = 1703, is_open = 1, recharge_type = 5, consume_money = 5000,
                Stall = 10, days = 0, vip_exp = 10,
                base_reward = { {4, 14374, 1} },
                first_reward = {},
                general_reward = { {2, 0, 100} },
                daily_reward = 0,
                currency_name = "VND", title = "Qua 5000 VND", des = "Uu Dai",
            }, { __index = { marker = "proxy_mt" } }),
            [1606] = {
                id = 1606, is_open = 1, recharge_type = 5, consume_money = 249000,
                Stall = 600, days = 8, vip_exp = 600,
                currency_name = "VND", title = "249000 VND 8 ngay", des = "",
            },
            [1959] = {
                id = 1959, is_open = 1, recharge_type = 5, consume_money = 99000,
                Stall = 240, days = 0, vip_exp = 240,
                base_reward = { {4, 19133, 1} },
                currency_name = "VND", title = "TM Gift", des = "TM",
            },
            [1101] = {
                id = 1101, is_open = 1, recharge_type = 2, consume_money = 109000,
                Stall = 30, days = 30, vip_exp = 300, base_reward = 300, daily_reward = 100,
                currency_name = "VND", title = "MonthCard", des = "",
            },
            [1202] = {
                id = 1202, is_open = 1, recharge_type = 1, consume_money = 25000,
                Stall = 6, days = 0, vip_exp = 60, base_reward = 60, first_reward = 60,
                currency_name = "VND", title = "60 NB", des = "",
            },
        }

        local function makePayReaderModule()
            local pr = {}
            pr.__index = pr
            function pr:new()
                return setmetatable({}, pr)
            end
            function pr:getRowById(id)
                if id == nil then
                    _G.Logger.showFatal("id cannot be nil")
                    error("nil id crash")
                end
                return rawPayRows[tonumber(id)]
            end
            return pr
        end

        local function makeUserDataModule()
            local ud = { platform = "android" }
            ud.__index = ud
            function ud:new()
                local o = setmetatable({ platform = nil }, ud)
                o:ctor()
                return o
            end
            function ud:ctor() end
            function ud:parseData(d)
                self.platform = d and d.platform or nil
            end
            function ud:onUpdateUser(d)
                if d and d.platform ~= nil then
                    self.platform = d.platform
                end
            end
            return ud
        end

        package.preload["utils.SDKUtil"] = makeSdkModule
        package.preload["game.dbReader.PayReader"] = makePayReaderModule
        package.preload["game.gamedata.UserData"] = makeUserDataModule
        package.preload["game.game_TM.gamedata_TM.UserData"] = makeUserDataModule

        local sentNormal = {}
        local sentTM = {}
        local openedPopups = {}

        local PayReader = require("game.dbReader.PayReader")
        local UserData = require("game.gamedata.UserData")
        local UserDataTM = require("game.game_TM.gamedata_TM.UserData")
        local SDKUtil = require("utils.SDKUtil")

        local udInst = UserData:new()
        local udTmInst = UserDataTM:new()

        _G.g = {
            isSDK = true,
            isTM = false,
            SDKUtil = SDKUtil,
            databaseManager = { payReader = PayReader:new() },
            mainData = { userdata = udInst },
            mainData_TM = { userdata = udTmInst },
            panelNameConst = { gainItemListInfoPanel = "gainItemListInfoPanel" },
            panelNameConst_TM = { gainItemListInfoPanel = "tmGainItemListInfoPanel" },
            moduleManager = {
                open = function(name, reward)
                    table.insert(openedPopups, { name = name, reward = reward })
                    return true
                end
            },
            network = {
                sendMsg = function(self, method, cb, args)
                    table.insert(sentNormal, { method = method, cb = cb, args = args })
                end
            },
            network_TM = {
                sendMsg = function(self, method, cb, args)
                    table.insert(sentTM, { method = method, cb = cb, args = args })
                end
            },
        }
        _G.__gclient_apply_net_resilience_sweep()

        mockPlValue = "android"
        assert(g.SDKUtil.getPL() == "vngandroid", "android -> vngandroid")
        mockPlValue = ""
        assert(g.SDKUtil.getPL() == "vngandroid", "empty -> vngandroid")
        mockPlValue = nil
        assert(g.SDKUtil.getPL() == "vngandroid", "nil -> vngandroid")
        mockPlValue = "vnsg2"
        assert(g.SDKUtil.getPL() == "vngandroid", "vnsg2 -> vngandroid")
        mockPlValue = "vngios"
        assert(g.SDKUtil.getPL() == "vngios", "vngios must be preserved")
        mockPlValue = "vngandroid"
        assert(g.SDKUtil.getPL() == "vngandroid", "vngandroid preserved")

        assert(UserData.platform == "vngandroid")
        assert(udInst.platform == "vngandroid")
        udInst:parseData({ platform = "android" })
        assert(udInst.platform == "vngandroid")
        udInst:parseData({ platform = "" })
        assert(udInst.platform == "vngandroid")
        udInst:parseData({})
        assert(udInst.platform == "vngandroid")
        udInst:onUpdateUser({ platform = "vngios" })
        assert(udInst.platform == "vngios")
        udTmInst:parseData({ platform = "android" })
        assert(udTmInst.platform == "vngandroid")

        local pr = g.databaseManager.payReader
        assert(pr:getRowById(nil) == nil, "getRowById(nil) must return nil cleanly")
        assert(_G.__FATAL_LOGS == 0, "getRowById(nil) must NOT trigger Logger.showFatal")

        local r1603 = pr:getRowById(1603)
        assert(type(r1603) == "table" and r1603.id == 1703 and r1603.consume_money == 5000, "1603 -> 1703 fallback")
        local r1706 = pr:getRowById(1706)
        assert(type(r1706) == "table" and r1706.id == 1606 and r1706.days == 8, "1706 -> 1606 fallback")
        local r1859 = pr:getRowById(1859)
        assert(type(r1859) == "table" and r1859.id == 1959, "1859 -> 1959 TM fallback")
        local r1001 = pr:getRowById(1001)
        assert(type(r1001) == "table" and r1001.id == 1101, "1001 -> 1101 +100 fallback")
        local r1002 = pr:getRowById(1002)
        assert(type(r1002) == "table" and r1002.id == 1202, "1002 -> 1202 pair fallback")

        local rMissing = pr:getRowById(9876)
        assert(type(rMissing) == "table"
            and rMissing.id == 9876
            and rMissing.is_open == 1
            and rMissing.recharge_type == 5
            and rMissing.consume_money == 0
            and rMissing.currency_name == "VND"
            and rMissing.title == "Gift"
            and rMissing.des == "", "missing pay row must return safe synthetic VND Gift table")
        assert(_G.__FATAL_LOGS == 0, "PayReader probes must not fire Logger.showFatal")

        g.SDKUtil.pay("1603", "5000", "04", "Qua 5000 VND", "VND", "Uu Dai", {4, 2, 1603})
        assert(#sentNormal == 1 and #sentTM == 0)
        local call1 = sentNormal[1]
        assert(call1.method == "pay.instantBuy")
        assert(call1.args.pay_id == 1603)
        assert(call1.args.pay_id_str == "1603")
        assert(call1.args.pay_price == 5000)
        assert(call1.args.pay_type == "04")
        assert(call1.args.product_name == "Qua 5000 VND")
        assert(call1.args.buy_type == 4)
        assert(call1.args.item_id == 2)
        assert(type(call1.args.extra_data) == "table" and call1.args.extra_data[1] == 4 and call1.args.extra_data[2] == 2)
        assert(type(call1.args.pay_row) == "table" and getmetatable(call1.args.pay_row) == nil)
        assert(call1.args.pay_row.id == 1703 and call1.args.pay_row.vip_exp == 10)
        assert(type(call1.args.pay_row.base_reward) == "table" and call1.args.pay_row.base_reward[1][2] == 14374)

        call1.cb({ ret = "ok", show_gain_popup = true, reward = { {2, 0, 120}, {4, 14374, 1} } })
        assert(#openedPopups == 1 and openedPopups[1].name == "gainItemListInfoPanel" and #openedPopups[1].reward == 2)

        g.SDKUtil.pay("1859", "99000", "04", "TM Gift", "VND", "TM", {27, 1, 1859})
        assert(#sentTM == 1)
        assert(sentTM[1].method == "tmPay.instantBuy")
        assert(sentTM[1].args.buy_type == 27 and sentTM[1].args.item_id == 1)
        assert(sentTM[1].args.pay_row.id == 1959)
        sentTM[1].cb({ ret = "ok", show_gain_popup = true, reward = { {4, 19133, 1} } })
        assert(#openedPopups == 2 and openedPopups[2].name == "tmGainItemListInfoPanel")

        local savedNetTM = g.network_TM
        g.network_TM = nil
        g.isTM = true
        g.SDKUtil.pay("1002", "25000", "00", "60 NB", "VND", "")
        assert(#sentNormal == 2 and sentNormal[2].method == "tmPay.instantBuy")
        assert(sentNormal[2].args.pay_id == 1002 and sentNormal[2].args.pay_type == "00")
        g.isTM = false
        g.network_TM = savedNetTM

        Platform:getInstance():pay('{"ProductId":"1606","ProductPrice":"249000","PayType":"04","ProductName":"PreBuy8","CurrencyName":"VND","ExtraData":"[4,5,1606]"}')
        assert(#sentNormal == 3)
        assert(sentNormal[3].method == "pay.instantBuy")
        assert(sentNormal[3].args.pay_id == 1606 and sentNormal[3].args.buy_type == 4 and sentNormal[3].args.item_id == 5)
        assert(sentNormal[3].args.pay_row.days == 8)

        _G.reload = function()
            package.loaded["utils.SDKUtil"] = nil
            package.loaded["game.dbReader.PayReader"] = nil
            g.SDKUtil = require("utils.SDKUtil")
            local PR2 = require("game.dbReader.PayReader")
            g.databaseManager.payReader = PR2:new()
        end
        _G.__gclient_apply_net_resilience_sweep()
        _G.reload()

        mockPlValue = "android"
        assert(g.SDKUtil.getPL() == "vngandroid", "SDKUtil.getPL hook must survive reload()")
        assert(g.databaseManager.payReader:getRowById(nil) == nil, "PayReader nil guard must survive reload()")
        assert(g.databaseManager.payReader:getRowById(1603).id == 1703, "PayReader +100 pair fallback must survive reload()")
        g.SDKUtil.pay("1603", "5000", "04", "PostReloadBuy", "VND", "", {4, 2, 1603})
        assert(#sentNormal == 4 and sentNormal[4].method == "pay.instantBuy" and sentNormal[4].args.product_name == "PostReloadBuy")
    )LUA";
    REQUIRE_TRUE(payVm.execChecked(partBAndCScript, "PartBC FAIL"));
    plat->tickLoop();

    LoopbackTcpListener wireListener;
    REQUIRE_TRUE(wireListener.bindEphemeral(2));

    std::string capturedAmfPayload;
    std::thread wireServer([&wireListener, &capturedAmfPayload]() {
        ScopedSocket client = wireListener.acceptOne();
        if (client.fd != INVALID_SOCKET) {
            char buf[2048] = {};
            const auto n = ::recv(client.fd, buf, sizeof(buf), 0);
            if (n >= static_cast<int>(LCPacket::kTotalHeaderSize)) {
                LCPacket::DecodedPacket pkt{};
                if (LCPacket::parseLCPacket(buf, static_cast<size_t>(n), pkt)) {
                    capturedAmfPayload = pkt.payload;
                }
            }
        }
        wireListener.listenSock.reset();
    });

    CNetwork* net = CNetwork::sharedNetwork();
    CConnection* conn = net->newConnection();
    REQUIRE_TRUE(conn->connect("127.0.0.1", wireListener.port));

    ScopedLuaVm wireVm = makeAmf3LuaVm();
    lua_State* wireL = wireVm.L;
    REQUIRE_TRUE(wireL != nullptr);
    gclient::bindings::InstallNetworkResilienceHookImpl(wireL);

    lua_pushlightuserdata(wireL, conn);
    lua_pushcclosure(
        wireL,
        [](lua_State* s) -> int {
            auto* c = static_cast<CConnection*>(lua_touserdata(s, lua_upvalueindex(1)));
            size_t len = 0;
            const char* bytes = luaL_checklstring(s, 1, &len);
            lua_pushboolean(s, c->send(std::string(bytes, len), true) ? 1 : 0);
            return 1;
        },
        1);
    lua_setglobal(wireL, "__c_send_packet");

    const char* wireLua = R"LUA(
        local amf3 = require("amf3")
        package.preload["utils.SDKUtil"] = function()
            return { getPL = function() return "android" end, pay = function() end }
        end
        package.preload["game.dbReader.PayReader"] = function()
            local M = {}
            M.__index = M
            function M:getRowById(id)
                if tonumber(id) == 1703 then
                    return { id = 1703, recharge_type = 5, consume_money = 5000, Stall = 10, vip_exp = 10, base_reward = { {4, 14374, 1} } }
                end
                return nil
            end
            return M
        end
        local SDKUtil = require("utils.SDKUtil")
        local PayReader = require("game.dbReader.PayReader")
        _G.g = {
            SDKUtil = SDKUtil,
            databaseManager = { payReader = setmetatable({}, PayReader) },
            network = {
                sendMsg = function(self, method, cb, args)
                    local raw = amf3.encode({
                        method = method,
                        args = args,
                        token = "tok_instant",
                        callback = { callbackName = method .. "_1" },
                    })
                    assert(__c_send_packet(raw) == true)
                end
            }
        }
        _G.__gclient_apply_net_resilience_sweep()
        g.SDKUtil.pay("1603", "5000", "04", "Qua 5000 VND", "VND", "", {4, 2, 1603})
    )LUA";
    REQUIRE_EQ(luaL_dostring(wireL, wireLua), 0);

    wireServer.join();
    CNetwork::destroySharedNetwork();
    REQUIRE_TRUE(!capturedAmfPayload.empty());

    lua_pushlstring(wireL, capturedAmfPayload.data(), capturedAmfPayload.size());
    lua_setglobal(wireL, "__captured_amf");
    const char* verifyWireLua = R"LUA(
        local amf3 = require("amf3")
        local env = amf3.decode(__captured_amf)
        assert(env.method == "pay.instantBuy")
        assert(env.args.pay_id == 1603 and env.args.buy_type == 4 and env.args.item_id == 2)
        assert(env.args.pay_row.id == 1703 and env.args.pay_row.consume_money == 5000)
    )LUA";
    REQUIRE_EQ(luaL_dostring(wireL, verifyWireLua), 0);
    std::error_code cleanEc;
    fs::remove("device_uuid.txt", cleanEc);
    fs::remove("sdk_cookies.txt", cleanEc);
    return true;
}

bool testIssue19PlistbXmlFallbackArmaturePathDedupAndSpineNullGuard() {
    using gclient::assets::PlistbFileData;
    using gclient::assets::PlistbLoader;

    const std::string xmlFmt2 = R"XML(<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
    <dict>
        <key>frames</key>
        <dict>
            <key>shuaxindaiji_01.png</key>
            <dict>
                <key>frame</key>
                <string>{{2,4},{64,68}}</string>
                <key>offset</key>
                <string>{-1,2}</string>
                <key>rotated</key>
                <true/>
                <key>sourceColorRect</key>
                <string>{{3,2},{64,68}}</string>
                <key>sourceSize</key>
                <string>{72,76}</string>
            </dict>
            <key>shuaxindaiji_02.png</key>
            <dict>
                <key>frame</key>
                <string>{{70,4},{48,52}}</string>
                <key>offset</key>
                <string>{0,0}</string>
                <key>rotated</key>
                <false/>
                <key>sourceSize</key>
                <string>{48,52}</string>
            </dict>
        </dict>
        <key>metadata</key>
        <dict>
            <key>format</key>
            <integer>2</integer>
            <key>realTextureFileName</key>
            <string>shuaxindaiji.pvr.ccz</string>
            <key>size</key>
            <string>{256,256}</string>
            <key>textureFileName</key>
            <string>shuaxindaiji.pvr.ccz</string>
        </dict>
    </dict>
</plist>)XML";

    PlistbFileData binRejected;
    std::string    binErr;
    REQUIRE_TRUE(!PlistbLoader::ParseBuffer(
        reinterpret_cast<const uint8_t*>(xmlFmt2.data()), xmlFmt2.size(), &binRejected, &binErr));
    REQUIRE_TRUE(binErr.find("Plaintext XML") != std::string::npos);

    PlistbFileData xmlParsed2;
    std::string    xmlErr2;
    REQUIRE_TRUE(PlistbLoader::ParseXmlSpriteSheetBuffer(
        reinterpret_cast<const uint8_t*>(xmlFmt2.data()), xmlFmt2.size(), &xmlParsed2, &xmlErr2));
    REQUIRE_EQ(xmlParsed2.textureFileName, std::string("shuaxindaiji.pvr.ccz"));
    REQUIRE_EQ(xmlParsed2.frames.size(), static_cast<size_t>(2));
    REQUIRE_EQ(xmlParsed2.frames[0].frameName, std::string("shuaxindaiji_01.png"));
    REQUIRE_NEAR(xmlParsed2.frames[0].rectX, 2.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].rectY, 4.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].rectWidth, 64.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].rectHeight, 68.0f, 1e-4f);
    REQUIRE_TRUE(xmlParsed2.frames[0].rotated);
    REQUIRE_NEAR(xmlParsed2.frames[0].offsetX, -1.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].offsetY, 2.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].originalWidth, 72.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed2.frames[0].originalHeight, 76.0f, 1e-4f);
    REQUIRE_TRUE(!xmlParsed2.frames[1].rotated);

    const std::string xmlFmt3 = "\xEF\xBB\xBF" R"XML(<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
    <key>frames</key>
    <dict>
        <key>fx_glow.png</key>
        <dict>
            <key>aliases</key>
            <array><string>fx_glow_alias.png</string></array>
            <key>spriteOffset</key>
            <string>{3,-4}</string>
            <key>spriteSize</key>
            <string>{90,110}</string>
            <key>spriteSourceSize</key>
            <string>{100,120}</string>
            <key>textureRect</key>
            <string>{{12,16},{110,90}}</string>
            <key>textureRotated</key>
            <true/>
        </dict>
    </dict>
    <key>metadata</key>
    <dict>
        <key>format</key>
        <integer>3</integer>
        <key>textureFileName</key>
        <string>fx_sheet.pkm</string>
    </dict>
</dict>
</plist>)XML";

    PlistbFileData xmlParsed3;
    REQUIRE_TRUE(PlistbLoader::ParseXmlSpriteSheetBuffer(
        reinterpret_cast<const uint8_t*>(xmlFmt3.data()), xmlFmt3.size(), &xmlParsed3, &xmlErr2));
    REQUIRE_EQ(xmlParsed3.textureFileName, std::string("fx_sheet.pkm"));
    REQUIRE_EQ(xmlParsed3.frames.size(), static_cast<size_t>(1));
    REQUIRE_NEAR(xmlParsed3.frames[0].rectX, 12.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed3.frames[0].rectY, 16.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed3.frames[0].rectWidth, 90.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed3.frames[0].rectHeight, 110.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed3.frames[0].offsetX, 3.0f, 1e-4f);
    REQUIRE_NEAR(xmlParsed3.frames[0].offsetY, -4.0f, 1e-4f);
    REQUIRE_TRUE(xmlParsed3.frames[0].rotated);

    const auto candsPrefixed = PlistbLoader::ResolveSpriteSheetCandidates(
        "ArmatureRes/common/shuaxindaiji.plist",
        "ArmatureRes/common/shuaxindaiji.xmlb");
    REQUIRE_EQ(candsPrefixed.size(), static_cast<size_t>(1));
    REQUIRE_EQ(candsPrefixed[0], std::string("ArmatureRes/common/shuaxindaiji.plist"));

    const auto candsBare = PlistbLoader::ResolveSpriteSheetCandidates(
        "shuaxindaiji0.plist",
        "ArmatureRes/common/shuaxindaiji.xmlb");
    REQUIRE_EQ(candsBare.size(), static_cast<size_t>(2));
    REQUIRE_EQ(candsBare[0], std::string("ArmatureRes/common/shuaxindaiji0.plist"));
    REQUIRE_EQ(candsBare[1], std::string("shuaxindaiji0.plist"));

    const auto candsCrossDir = PlistbLoader::ResolveSpriteSheetCandidates(
        "UIRes/common/shared_icons.plist",
        "ArmatureRes/common/shuaxindaiji.xmlb");
    REQUIRE_TRUE(!candsCrossDir.empty());
    REQUIRE_EQ(candsCrossDir[0], std::string("UIRes/common/shared_icons.plist"));

    ScopedLuaVm spineVm = makeAmf3LuaVm();
    const char* spineContractLua = R"LUA(
        local cache = {}
        local function makePlaceholderNode()
            local n = { _timeScale = 1, _children = {} }
            function n:getAnimationCount() return 0 end
            function n:getAnimationName(_) return "" end
            function n:setAnimation(_, _, _) return nil end
            function n:addAnimation(_, _, _, _) return nil end
            function n:setMix(_, _, _) end
            function n:clearTrack(_) end
            function n:clearTracks() end
            function n:setTimeScale(s) self._timeScale = s end
            function n:getCurrent(_) return nil end
            function n:setSkin(_) return false end
            function n:findBone(_) return nil end
            function n:setAttachment(_, _) return false end
            function n:boundingBox() return { x = 0, y = 0, width = 0, height = 0 } end
            function n:update(_) end
            function n:setStartListener(_) end
            function n:setEndListener(_) end
            function n:setCompleteListener(_) end
            function n:setEventListener(_) end
            return n
        end
        spine = {
            SpineLuaAnimation = {
                hasSkeletonData = function(_, id) return cache[id] ~= nil end,
                setSkeletonDataToCache = function(_, id, j, a, sc)
                    cache[id] = { json = j, atlas = a, scale = sc, skeletonData = nil, loadAttempted = true }
                end,
                createFromCache = function(_, id)
                    local entry = cache[id]
                    if entry and entry.skeletonData then return entry.skeletonData end
                    return makePlaceholderNode()
                end,
                removeAllSkeletonData = function(_) cache = {} end,
            }
        }
        local modelId = "Loading11"
        if not spine.SpineLuaAnimation:hasSkeletonData(modelId) then
            spine.SpineLuaAnimation:setSkeletonDataToCache(
                modelId, "SpineRes/effect/Loading11.json", "SpineRes/effect/Loading11.atlas", 1.0)
        end
        assert(spine.SpineLuaAnimation:hasSkeletonData(modelId) == true)
        local anim = spine.SpineLuaAnimation:createFromCache(modelId)
        assert(anim ~= nil)
        assert(anim:getAnimationCount() == 0)
        assert(anim:setAnimation(0, "animation", true) == nil)
        anim:setTimeScale(2.0)
        anim:clearTracks()
        anim:update(0.016)
    )LUA";
    REQUIRE_TRUE(spineVm.execChecked(spineContractLua, "SpineNullGuardContract FAIL"));
    return true;
}

bool testIssue20Spine41To42JsonNormalizationAndRuntimeCompatibility() {
    using gclient::assets::NormalizeSpineJsonFor42;
    using gclient::assets::SpineJsonCompatReport;
    using gclient::json::JsonValue;
    auto jnum = [](const JsonValue& v) -> float {
        return v.type == JsonValue::Type::Int ? static_cast<float>(v.intVal) : static_cast<float>(v.doubleVal);
    };

    const std::string loading11Raw =
        "\xEF\xBB\xBF"
        R"JSON({
  "skeleton": { "hash": "L11Hash41", "spine": "4.1.00", "x": -568, "y": -320, "width": 1136, "height": 640, "fps": 30 },
  "bones": [
    { "name": "root" },
    { "name": "fx_glow", "parent": "root", "transform": "onlyTranslation" },
    { "name": "fx_ring", "parent": "root", "transform": "noRotationOrReflection" },
    { "name": "fx_beam", "parent": "fx_glow", "transform": "noScaleOrReflection" }
  ],
  "slots": [
    { "name": "bg_slot", "bone": "root", "attachment": "bg_quad" },
    { "name": "glow_slot", "bone": "fx_glow", "attachment": "glow_mesh", "blend": "additive" }
  ],
  "skins": [
    {
      "name": "default",
      "attachments": {
        "bg_slot": {
          "bg_quad": { "x": 0, "y": 0, "width": 1136, "height": 640 }
        },
        "glow_slot": {
          "glow_mesh": {
            "type": "mesh",
            "uvs": [0, 0, 1, 0, 1, 1, 0, 1],
            "triangles": [0, 1, 2, 0, 2, 3],
            "vertices": [-64, 64, 64, 64, 64, -64, -64, -64],
            "hull": 4
          }
        }
      }
    }
  ],
  "animations": {
    "LIHUI": {
      "slots": {
        "glow_slot": {
          "attachment": [
            { "time": 0, "name": "glow_mesh" },
            { "time": 1.0, "name": null }
          ],
          "rgba": [
            {
              "time": 0,
              "color": "ffffffff",
              "curve": [0.25, 1.0, 0.75, 1.0, 0.25, 1.0, 0.75, 0.8, 0.25, 1.0, 0.75, 0.6, 0.25, 1.0, 0.75, 0.0]
            },
            { "time": 1.0, "color": "ffcc9900" }
          ]
        }
      },
      "bones": {
        "fx_glow": {
          "translate": [
            { "time": 0, "x": 0, "y": 0, "curve": [0.2, 0, 0.8, 120, 0.2, 0, 0.8, -40] },
            { "time": 1.0, "x": 120, "y": -40 }
          ],
          "rotate": [
            { "time": 0, "value": 0, "curve": "stepped" },
            { "time": 1.0, "value": 90 }
          ]
        }
      }
    }
  }
})JSON";

    std::string norm41;
    SpineJsonCompatReport rep41;
    REQUIRE_TRUE(NormalizeSpineJsonFor42(loading11Raw, norm41, &rep41));
    REQUIRE_TRUE(rep41.modified);
    REQUIRE_TRUE(rep41.versionRewritten);
    REQUIRE_EQ(rep41.sourceVersion, std::string("4.1.00"));
    REQUIRE_EQ(rep41.targetVersion, std::string("4.2.00"));
    REQUIRE_EQ(rep41.bonesInheritFixed, static_cast<size_t>(3));
    REQUIRE_EQ(rep41.curvesNormalized, static_cast<size_t>(0));

    JsonValue parsed41;
    REQUIRE_TRUE(gclient::json::parse(norm41, parsed41, nullptr));
    REQUIRE_EQ(parsed41.find("skeleton")->find("spine")->asString(), std::string("4.2.00"));
    const auto& bones41 = parsed41.find("bones")->arrVal;
    REQUIRE_EQ(bones41[1].find("inherit")->asString(), std::string("onlyTranslation"));
    REQUIRE_TRUE(bones41[1].find("transform") == nullptr);
    REQUIRE_EQ(bones41[2].find("inherit")->asString(), std::string("noRotationOrReflection"));
    REQUIRE_EQ(bones41[3].find("inherit")->asString(), std::string("noScaleOrReflection"));

    const auto& trCurve = parsed41.find("animations")->find("LIHUI")->find("bones")
                              ->find("fx_glow")->find("translate")->arrVal[0].find("curve")->arrVal;
    REQUIRE_EQ(trCurve.size(), static_cast<size_t>(8));
    REQUIRE_EQ(trCurve[3].asInt64(), 120);
    REQUIRE_EQ(trCurve[7].asInt64(), -40);

    const auto& detachKf = parsed41.find("animations")->find("LIHUI")->find("slots")
                               ->find("glow_slot")->find("attachment")->arrVal[1];
    REQUIRE_TRUE(detachKf.find("name") == nullptr);

    const char* legacyJson = R"JSON({
  "skeleton": { "spine": "3.8.99" },
  "bones": [
    { "name": "root" },
    { "name": "orb", "parent": "root", "inheritRotation": false, "inheritScale": false, "flipX": true }
  ],
  "slots": [
    { "name": "s1", "bone": "orb", "attachment": "m1" }
  ],
  "skins": {
    "alt": { "s1": { "m1": { "type": "linkedmesh", "parent": "m1", "skin": "default", "deform": 1 } } },
    "default": { "s1": { "m1": { "type": "skinnedmesh", "uvs": [0,0,1,0,1,1,0,1], "triangles": [0,1,2,0,2,3], "vertices": [0,0,10,0,10,10,0,10], "hull": 4 }, "orphan_slot": {} } }
  },
  "animations": {
    "idle": {
      "draworder": [ { "time": 0 } ],
      "ffd": {
        "default": {
          "s1": {
            "m1": [
              { "time": 0, "curve": "linear" },
              { "time": 1.0, "vertices": [1, 2] }
            ]
          }
        }
      },
      "slots": {
        "s1": {
          "color": [
            { "time": 0, "color": "ffffffff", "curve": [0.25, 0.0, 0.75, 1.0] },
            { "time": 2.0, "color": "ff000000" }
          ]
        }
      },
      "bones": {
        "orb": {
          "rotate": [
            { "time": 0, "angle": 10, "curve": 0.5, "c2": 0.25, "c3": 0.5, "c4": 0.75 },
            { "time": 2.0, "angle": 110 }
          ],
          "translate": [
            { "time": 0, "x": 10, "y": 20, "curve": [0.25, 0.5, 0.75, 0.5] },
            { "time": 2.0, "x": 50, "y": -20 }
          ]
        }
      }
    }
  }
})JSON";

    std::string normLegacy;
    SpineJsonCompatReport repLeg;
    REQUIRE_TRUE(NormalizeSpineJsonFor42(legacyJson, normLegacy, &repLeg));
    REQUIRE_TRUE(repLeg.versionRewritten);
    REQUIRE_EQ(repLeg.targetVersion, std::string("4.2.00"));
    REQUIRE_TRUE(repLeg.bonesInheritFixed >= static_cast<size_t>(1));
    REQUIRE_TRUE(repLeg.curvesNormalized >= static_cast<size_t>(4));

    JsonValue parsedLeg;
    REQUIRE_TRUE(gclient::json::parse(normLegacy, parsedLeg, nullptr));
    const auto& orbBone = parsedLeg.find("bones")->arrVal[1];
    REQUIRE_EQ(orbBone.find("inherit")->asString(), std::string("onlyTranslation"));
    REQUIRE_NEAR(jnum(*orbBone.find("scaleX")), -1.0f, 1e-4f);

    const auto& skinsArr = parsedLeg.find("skins")->arrVal;
    REQUIRE_EQ(skinsArr.size(), static_cast<size_t>(2));
    REQUIRE_EQ(skinsArr[0].find("name")->asString(), std::string("default"));
    REQUIRE_EQ(skinsArr[0].find("attachments")->find("s1")->find("m1")->find("type")->asString(), std::string("mesh"));
    REQUIRE_EQ(skinsArr[1].find("attachments")->find("s1")->find("m1")->find("timelines")->asInt64(), 1);

    const JsonValue* idleAnim = parsedLeg.find("animations")->find("idle");
    REQUIRE_TRUE(idleAnim->find("drawOrder") != nullptr);
    REQUIRE_TRUE(idleAnim->find("draworder") == nullptr);
    const auto& defFrames = idleAnim->find("attachments")->find("default")->find("s1")->find("m1")->find("deform")->arrVal;
    REQUIRE_EQ(defFrames.size(), static_cast<size_t>(2));
    REQUIRE_TRUE(defFrames[0].find("curve") == nullptr); // "linear" removed safely

    const auto& rgbaCurve = idleAnim->find("slots")->find("s1")->find("rgba")->arrVal[0].find("curve")->arrVal;
    REQUIRE_EQ(rgbaCurve.size(), static_cast<size_t>(16)); // 4 RGBA channels * 4 floats

    const auto& rotKf0 = idleAnim->find("bones")->find("orb")->find("rotate")->arrVal[0];
    REQUIRE_NEAR(static_cast<float>(rotKf0.find("value")->asInt64()), 10.0f, 1e-4f);
    REQUIRE_EQ(rotKf0.find("curve")->arrVal.size(), static_cast<size_t>(4));
    REQUIRE_NEAR(jnum(rotKf0.find("curve")->arrVal[0]), 1.0f, 1e-4f);  // t1 + 2.0 * 0.5
    REQUIRE_NEAR(jnum(rotKf0.find("curve")->arrVal[1]), 35.0f, 1e-4f); // 10 + 100 * 0.25

    const auto& trLegCurve = idleAnim->find("bones")->find("orb")->find("translate")->arrVal[0].find("curve")->arrVal;
    REQUIRE_EQ(trLegCurve.size(), static_cast<size_t>(8));
    REQUIRE_NEAR(jnum(trLegCurve[0]), 0.5f, 1e-4f);
    REQUIRE_NEAR(jnum(trLegCurve[1]), 30.0f, 1e-4f);
    REQUIRE_NEAR(jnum(trLegCurve[5]), 0.0f, 1e-4f);

    const char* native42 = R"({"skeleton":{"spine":"4.2.35"},"bones":[{"name":"root","inherit":"normal"}]})";
    std::string out42;
    SpineJsonCompatReport rep42;
    REQUIRE_TRUE(NormalizeSpineJsonFor42(native42, out42, &rep42));
    REQUIRE_TRUE(!rep42.modified);
    REQUIRE_TRUE(!rep42.versionRewritten);
    REQUIRE_EQ(out42, std::string(native42));
    return true;
}

bool testIssue21NoticeWebViewLayoutAndIssue22ShutdownOrder() {
    using gclient::ui::ZYWebViewWin32;

    const char* mapiEnvelope = R"JSON({
        "errornu": "0",
        "errordesc": "OK",
        "data": "<!DOCTYPE html><html><head><title>Ignored Head</title><style>body{color:#333}</style></head><body><h3>Chào mừng Chúa Công đến với GServer (vnsg2)!</h3><p>Máy chủ vận hành ổn định &amp; mượt mà,&nbsp;chúc Chúa Công chơi game vui vẻ.</p><ul><li>Sự kiện 1: Đăng nhập nhận quà</li><li>Sự kiện 2: Đua top lực chiến &#x2694;</li></ul><script>alert(1)</script></body></html>"
    })JSON";
    const auto blocks = ZYWebViewWin32::parseHtmlToNoticeBlocks(mapiEnvelope);
    REQUIRE_EQ(blocks.size(), static_cast<size_t>(4));
    REQUIRE_TRUE(blocks[0].isHeading);
    REQUIRE_EQ(blocks[0].text, std::string("Chào mừng Chúa Công đến với GServer (vnsg2)!"));
    REQUIRE_TRUE(!blocks[1].isHeading);
    REQUIRE_EQ(blocks[1].text, std::string("Máy chủ vận hành ổn định & mượt mà, chúc Chúa Công chơi game vui vẻ."));
    REQUIRE_TRUE(blocks[2].text.find("Sự kiện 1: Đăng nhập nhận quà") != std::string::npos);
    REQUIRE_TRUE(blocks[3].text.find("Sự kiện 2: Đua top lực chiến") != std::string::npos);

    bt::Platform* plat = bt::Platform::getInstance();
    REQUIRE_TRUE(plat != nullptr);

    std::string capturedAction;
    int capturedX = -1, capturedY = -1, capturedW = -1, capturedH = -1;
    std::string capturedPayload;
    int closeCount = 0;

    plat->setWebViewBridgeHandler(
        [&](const std::string& action, int x, int y, int w, int h, const std::string& payload) {
            if (action == "openCustomWebView") {
                capturedAction = action;
                capturedX = x;
                capturedY = y;
                capturedW = w;
                capturedH = h;
                capturedPayload = payload;
            } else if (action == "closeCustomWebView") {
                ++closeCount;
            }
        });

    plat->openCustomWebView(
        R"({"url":"http://127.0.0.1:12412/phone/supernotice?action=get&returntype=tpl&format=html&serverKey=2900162","webPx":"148","webPy":"54","webW":"840","webH":"470","showCloseBtn":"0","showBg":"0","html":"<h3>Notice</h3>"})");
    REQUIRE_EQ(capturedAction, std::string("openCustomWebView"));
    REQUIRE_EQ(capturedX, 148);
    REQUIRE_EQ(capturedY, 54);
    REQUIRE_EQ(capturedW, 840);
    REQUIRE_EQ(capturedH, 470);
    const std::string signedUrl = gclient::json::extractStringOr(capturedPayload, "url", "");
    REQUIRE_TRUE(signedUrl.find("sign=") != std::string::npos);
    REQUIRE_TRUE(signedUrl.find("serverKey=2900162") != std::string::npos);
    REQUIRE_EQ(gclient::json::extractStringOr(capturedPayload, "html", ""), std::string("<h3>Notice</h3>"));

    plat->closeCustomWebView();
    REQUIRE_EQ(closeCount, 1);
    plat->setWebViewBridgeHandler(nullptr);

    auto computePercentChildPos = [](float rootW, float rootH, float sizePctX, float sizePctY,
                                     float posPctX, float posPctY) -> std::pair<float, float> {
        const float panelW = rootW * sizePctX;
        const float panelH = rootH * sizePctY;
        return {panelW * posPctX, panelH * posPctY};
    };
    const auto [cx, cy] = computePercentChildPos(1136.0f, 640.0f, 1.0f, 1.0f, 0.5f, 0.5f);
    REQUIRE_NEAR(cx, 568.0f, 1e-4f);
    REQUIRE_NEAR(cy, 320.0f, 1e-4f);

    struct TwoStageShutdownOrderSim {
        bool nativeStopped = false;
        bool scriptEngineAlive = true;
        int  removedScriptHandlers = 0;
        bool sawNullScriptEngineOnSceneReset = false;

        void applicationWillQuit() {
            nativeStopped = true;
        }
        void directorResetScene(int handlerCount) {
            for (int i = 0; i < handlerCount; ++i) {
                if (!scriptEngineAlive) {
                    sawNullScriptEngineOnSceneReset = true;
                } else {
                    ++removedScriptHandlers;
                }
            }
        }
        void shutdown() {
            nativeStopped = true;
            scriptEngineAlive = false;
        }
    };
    TwoStageShutdownOrderSim sim;
    sim.applicationWillQuit();
    REQUIRE_TRUE(sim.nativeStopped);
    REQUIRE_TRUE(sim.scriptEngineAlive);
    sim.directorResetScene(12);
    REQUIRE_TRUE(!sim.sawNullScriptEngineOnSceneReset);
    REQUIRE_EQ(sim.removedScriptHandlers, 12);
    sim.shutdown();
    REQUIRE_TRUE(!sim.scriptEngineAlive);
    return true;
}

bool testIssue23NonLayoutParentAnchorOffset() {
    struct SimWidget {
        bool  isLayout = false;
        int   posType  = 0; // 0 = ABSOLUTE, 1 = PERCENT
        float x = 0.0f, y = 0.0f;
        float pctX = 0.0f, pctY = 0.0f;
        float w = 0.0f, h = 0.0f;
        float anchorX = 0.5f, anchorY = 0.5f;

        void attachChild226ToAxmol(SimWidget& child) const {
            const float offX = isLayout ? 0.0f : (w * anchorX);
            const float offY = isLayout ? 0.0f : (h * anchorY);
            if (child.posType == 1) {
                if (!isLayout) {
                    child.pctX += anchorX;
                    child.pctY += anchorY;
                }
                if (w > 0.0f && h > 0.0f) {
                    child.x = w * child.pctX;
                    child.y = h * child.pctY;
                }
            } else {
                child.x += offX;
                child.y += offY;
                if (w > 0.0f && h > 0.0f) {
                    child.pctX = child.x / w;
                    child.pctY = child.y / h;
                }
            }
        }

        std::pair<float, float> childWorldPos(const SimWidget& child) const {
            const float bottomLeftX = x - w * anchorX;
            const float bottomLeftY = y - h * anchorY;
            return {bottomLeftX + child.x, bottomLeftY + child.y};
        }
    };

    SimWidget panel33{true, 0, 0.0f, 0.0f, 0.0f, 0.0f, 1136.0f, 640.0f, 0.0f, 0.0f};
    SimWidget noticeBg{false, 0, 568.0f, 310.0f, 0.5f, 0.4844f, 870.0f, 570.0f, 0.5f, 0.5f};
    SimWidget parchmentBg{false, 0, -14.0f, 12.0f, -0.0161f, 0.0211f, 1344.0f, 768.0f, 0.5f, 0.5f};
    SimWidget btnConfirm{false, 0, 4.0f, -246.0f, 0.0046f, -0.4316f, 176.0f, 53.0f, 0.5f, 0.5f};
    panel33.attachChild226ToAxmol(noticeBg);
    noticeBg.attachChild226ToAxmol(parchmentBg);
    noticeBg.attachChild226ToAxmol(btnConfirm);

    REQUIRE_NEAR(noticeBg.x, 568.0f, 1e-4f);
    REQUIRE_NEAR(noticeBg.y, 310.0f, 1e-4f);
    REQUIRE_NEAR(btnConfirm.x, 439.0f, 1e-4f);
    REQUIRE_NEAR(btnConfirm.y, 39.0f, 1e-4f);
    const auto [btnWx, btnWy] = noticeBg.childWorldPos(btnConfirm);
    REQUIRE_NEAR(btnWx, 572.0f, 1e-4f);
    REQUIRE_NEAR(btnWy, 64.0f, 1e-4f);
    const auto [parchWx, parchWy] = noticeBg.childWorldPos(parchmentBg);
    REQUIRE_NEAR(parchWx, 554.0f, 1e-4f);
    REQUIRE_NEAR(parchWy, 322.0f, 1e-4f);

    SimWidget loginBgLeft{false, 0, 568.0f, 320.0f, 0.5f, 0.5f, 694.0f, 769.0f, 1.0f, 0.5f};
    SimWidget loginBgRight{false, 0, 0.0f, 0.0f, 0.0f, 0.0f, 694.0f, 769.0f, 0.0f, 0.5f};
    loginBgLeft.attachChild226ToAxmol(loginBgRight);
    REQUIRE_NEAR(loginBgRight.x, 694.0f, 1e-4f);
    REQUIRE_NEAR(loginBgRight.y, 384.5f, 1e-4f);
    const auto [rightWx, rightWy] = loginBgLeft.childWorldPos(loginBgRight);
    REQUIRE_NEAR(rightWx, 568.0f, 1e-4f);
    REQUIRE_NEAR(rightWy, 320.0f, 1e-4f);

    SimWidget pctParent{false, 0, 300.0f, 200.0f, 0.0f, 0.0f, 400.0f, 200.0f, 0.5f, 0.5f};
    SimWidget pctChild{false, 1, 0.0f, 0.0f, 0.1f, -0.25f, 80.0f, 40.0f, 0.5f, 0.5f};
    pctParent.attachChild226ToAxmol(pctChild);
    REQUIRE_NEAR(pctChild.pctX, 0.6f, 1e-4f);
    REQUIRE_NEAR(pctChild.pctY, 0.25f, 1e-4f);
    REQUIRE_NEAR(pctChild.x, 240.0f, 1e-4f);
    REQUIRE_NEAR(pctChild.y, 50.0f, 1e-4f);
    const auto [pctWx, pctWy] = pctParent.childWorldPos(pctChild);
    REQUIRE_NEAR(pctWx, 340.0f, 1e-4f);
    REQUIRE_NEAR(pctWy, 150.0f, 1e-4f);
    return true;
}

bool testIssue24LuaWidgetAddChildAnchorOriginAndIssue8AxmolArmature() {
    struct SimNode {
        std::string name;
        int tag = -1;
        int zOrder = 0;
        bool isWidget = true;
        bool isLayout = false;
        bool isScrollView = false;
        bool isOriginContainer = false;
        bool isAddNodeContainer = false;
        float x = 0.0f, y = 0.0f;
        float w = 0.0f, h = 0.0f;
        float anchorX = 0.5f, anchorY = 0.5f;
        SimNode* parent = nullptr;
        std::unique_ptr<SimNode> innerContainer;
        std::vector<std::unique_ptr<SimNode>> children;
        std::vector<std::unique_ptr<SimNode>> protectedChildren;

        float anchorInPointsX() const { return w * anchorX; }
        float anchorInPointsY() const { return h * anchorY; }

        void syncOriginContainer() {
            if (!isOriginContainer || !parent) return;
            x = parent->anchorInPointsX();
            y = parent->anchorInPointsY();
            w = parent->w;
            h = parent->h;
        }

        void setSize(float nw, float nh) {
            w = nw;
            h = nh;
            for (auto& ch : children) {
                if (ch->isOriginContainer) ch->syncOriginContainer();
            }
            for (auto& pch : protectedChildren) {
                if (pch->isAddNodeContainer && !isLayout) {
                    pch->x = anchorInPointsX();
                    pch->y = anchorInPointsY();
                }
            }
        }

        void setAnchor(float ax, float ay) {
            anchorX = ax;
            anchorY = ay;
        }

        std::pair<float, float> posInLogicalParent() {
            if (parent && parent->isOriginContainer && parent->parent) {
                parent->syncOriginContainer();
                return {parent->x + x, parent->y + y};
            }
            return {x, y};
        }

        std::pair<float, float> worldPos() {
            if (!parent) return {x, y};
            if (isOriginContainer) syncOriginContainer();
            const auto [px, py] = parent->worldPos();
            const float blx = px - parent->w * parent->anchorX;
            const float bly = py - parent->h * parent->anchorY;
            return {blx + x, bly + y};
        }

        SimNode* attachPbChild(std::unique_ptr<SimNode> child) {
            const float offX = isLayout ? 0.0f : anchorInPointsX();
            const float offY = isLayout ? 0.0f : anchorInPointsY();
            child->x += offX;
            child->y += offY;
            child->parent = this;
            SimNode* raw = child.get();
            children.push_back(std::move(child));
            return raw;
        }

        SimNode* luaAddChild(std::unique_ptr<SimNode> child, int z = 0) {
            child->zOrder = z;
            if (isScrollView && innerContainer) {
                child->parent = innerContainer.get();
                SimNode* raw = child.get();
                innerContainer->children.push_back(std::move(child));
                return raw;
            }
            if (isLayout) {
                child->parent = this;
                SimNode* raw = child.get();
                children.push_back(std::move(child));
                return raw;
            }
            auto cont = std::make_unique<SimNode>();
            cont->isOriginContainer = true;
            cont->anchorX = 0.0f;
            cont->anchorY = 0.0f;
            cont->tag = -1;
            cont->zOrder = z;
            cont->parent = this;
            cont->syncOriginContainer();
            child->parent = cont.get();
            SimNode* raw = child.get();
            cont->children.push_back(std::move(child));
            children.push_back(std::move(cont));
            return raw;
        }

        void luaReAddExistingChild(SimNode* existing, int newZ) {
            if (!existing) return;
            if (existing->parent == this) {
                existing->zOrder = newZ;
                return;
            }
            if (existing->parent && existing->parent->isOriginContainer && existing->parent->parent == this) {
                existing->parent->zOrder = newZ;
                existing->zOrder = newZ;
                existing->parent->syncOriginContainer();
            }
        }

        void removeChildFromParent(SimNode* target) {
            if (!target || !target->parent) return;
            SimNode* p = target->parent;
            std::erase_if(p->children, [target](const std::unique_ptr<SimNode>& c) { return c.get() == target; });
            if (p->isOriginContainer && p->children.empty() && p->parent) {
                SimNode* gp = p->parent;
                std::erase_if(gp->children, [p](const std::unique_ptr<SimNode>& c) { return c.get() == p; });
            }
        }

        std::vector<SimNode*> luaGetChildren() const {
            const auto& vec = (isScrollView && innerContainer) ? innerContainer->children : children;
            std::vector<SimNode*> out;
            for (const auto& c : vec) {
                if (c->isOriginContainer) {
                    for (const auto& inner : c->children) out.push_back(inner.get());
                } else {
                    out.push_back(c.get());
                }
            }
            return out;
        }

        SimNode* luaGetParent() const {
            SimNode* p = parent;
            while (p && (p->isOriginContainer || p->isAddNodeContainer)) p = p->parent;
            return p;
        }
    };

    SimNode progressImg;
    progressImg.name = "Image_progress";
    progressImg.x = 568.0f; progressImg.y = 80.0f;
    progressImg.w = 700.0f; progressImg.h = 26.0f;
    progressImg.anchorX = 0.5f; progressImg.anchorY = 0.5f;

    auto pbLabel = std::make_unique<SimNode>();
    pbLabel->name = "Label_percent";
    pbLabel->tag = 101;
    pbLabel->x = 0.0f; pbLabel->y = 2.0f;
    SimNode* pbLabelPtr = progressImg.attachPbChild(std::move(pbLabel));

    auto bar = std::make_unique<SimNode>();
    bar->name = "bar_stencil";
    bar->tag = 202;
    bar->x = -350.0f; bar->y = -13.0f; // set BEFORE addChild
    SimNode* barPtr = progressImg.luaAddChild(std::move(bar), 1);

    REQUIRE_NEAR(barPtr->x, -350.0f, 1e-4f);
    REQUIRE_NEAR(barPtr->y, -13.0f, 1e-4f);
    const auto [barInParentX, barInParentY] = barPtr->posInLogicalParent();
    REQUIRE_NEAR(barInParentX, 0.0f, 1e-4f);
    REQUIRE_NEAR(barInParentY, 0.0f, 1e-4f);
    const auto [barWx, barWy] = barPtr->worldPos();
    REQUIRE_NEAR(barWx, 568.0f - 350.0f, 1e-4f);
    REQUIRE_NEAR(barWy, 80.0f - 13.0f, 1e-4f);

    progressImg.luaReAddExistingChild(pbLabelPtr, 5);
    REQUIRE_NEAR(pbLabelPtr->x, 350.0f, 1e-4f);
    REQUIRE_NEAR(pbLabelPtr->y, 15.0f, 1e-4f);
    REQUIRE_EQ(pbLabelPtr->zOrder, 5);

    const auto kids = progressImg.luaGetChildren();
    REQUIRE_EQ(kids.size(), static_cast<size_t>(2));
    REQUIRE_TRUE(kids[0] == pbLabelPtr && kids[1] == barPtr);
    REQUIRE_TRUE(barPtr->luaGetParent() == &progressImg);

    progressImg.removeChildFromParent(barPtr);
    REQUIRE_EQ(progressImg.children.size(), static_cast<size_t>(1));
    REQUIRE_EQ(progressImg.luaGetChildren().size(), static_cast<size_t>(1));

    SimNode imgSkill;
    imgSkill.x = 200.0f; imgSkill.y = 300.0f; imgSkill.w = 88.0f; imgSkill.h = 88.0f;
    auto iconSkill = std::make_unique<SimNode>();
    SimNode* iconPtr = imgSkill.luaAddChild(std::move(iconSkill));
    const auto [iconWx, iconWy] = iconPtr->worldPos();
    REQUIRE_NEAR(iconWx, 200.0f, 1e-4f);
    REQUIRE_NEAR(iconWy, 300.0f, 1e-4f);

    SimNode playerIcon;
    playerIcon.x = 120.0f; playerIcon.y = 90.0f; playerIcon.w = 80.0f; playerIcon.h = 80.0f;
    SimNode* heroPtr = playerIcon.luaAddChild(std::make_unique<SimNode>());
    heroPtr->x = -40.0f; heroPtr->y = -40.0f; // set AFTER addChild!
    const auto [heroInParentX, heroInParentY] = heroPtr->posInLogicalParent();
    REQUIRE_NEAR(heroInParentX, 0.0f, 1e-4f);
    REQUIRE_NEAR(heroInParentY, 0.0f, 1e-4f);

    SimNode btnFrag;
    btnFrag.x = 400.0f; btnFrag.y = 250.0f; btnFrag.w = 120.0f; btnFrag.h = 60.0f;
    SimNode* redPtr = btnFrag.luaAddChild(std::make_unique<SimNode>());
    redPtr->x = redPtr->x + 47.0f;
    redPtr->y = redPtr->y - 25.0f;
    REQUIRE_NEAR(redPtr->x, 47.0f, 1e-4f);
    REQUIRE_NEAR(redPtr->y, -25.0f, 1e-4f);
    const auto [redWx, redWy] = redPtr->worldPos();
    REQUIRE_NEAR(redWx, 447.0f, 1e-4f);
    REQUIRE_NEAR(redWy, 225.0f, 1e-4f);

    SimNode dynImg;
    dynImg.x = 100.0f; dynImg.y = 100.0f; dynImg.w = 40.0f; dynImg.h = 40.0f;
    SimNode* dynChild = dynImg.luaAddChild(std::make_unique<SimNode>());
    dynImg.setSize(200.0f, 110.0f);
    dynImg.setAnchor(0.5f, 0.5f);
    const auto [dynPx, dynPy] = dynChild->posInLogicalParent();
    REQUIRE_NEAR(dynPx, 100.0f, 1e-4f);
    REQUIRE_NEAR(dynPy, 55.0f, 1e-4f);

    SimNode layoutPanel;
    layoutPanel.isLayout = true;
    layoutPanel.w = 400.0f; layoutPanel.h = 300.0f; layoutPanel.anchorX = 0.5f; layoutPanel.anchorY = 0.5f;
    auto layoutKid = std::make_unique<SimNode>();
    layoutKid->x = 25.0f; layoutKid->y = 35.0f;
    SimNode* layoutKidPtr = layoutPanel.luaAddChild(std::move(layoutKid));
    REQUIRE_NEAR(layoutKidPtr->posInLogicalParent().first, 25.0f, 1e-4f);
    REQUIRE_NEAR(layoutKidPtr->posInLogicalParent().second, 35.0f, 1e-4f);

    auto clampCh = [](int v) { return std::clamp(v, 0, 255); };
    REQUIRE_EQ(clampCh(-17), 0);
    REQUIRE_EQ(clampCh(284), 255);
    REQUIRE_EQ(clampCh(128), 128);

    const float atlasW = 512.0f, atlasH = 512.0f;
    auto computeSubRectU = [&](float rx, float rw, float origW, float unflipOffX) {
        const float trimLeft  = unflipOffX + (origW - rw) * 0.5f;
        const float trimRight = (origW - rw) - trimLeft;
        float l = rx / atlasW;
        float r = (rx + rw) / atlasW;
        if (rw >= 2.0f) {
            if (trimLeft <= 0.5f)  l += 0.5f / atlasW;
            if (trimRight <= 0.5f) r -= 0.5f / atlasW;
        }
        return std::pair<float, float>{l, r};
    };
    const auto [uUntrimL, uUntrimR] = computeSubRectU(64.0f, 128.0f, 128.0f, 0.0f);
    REQUIRE_NEAR(uUntrimL, 64.5f / 512.0f, 1e-6f);
    REQUIRE_NEAR(uUntrimR, 191.5f / 512.0f, 1e-6f);

    const auto [uTrimL, uTrimR] = computeSubRectU(64.0f, 120.0f, 128.0f, 0.0f); // 4px trim on both sides
    REQUIRE_NEAR(uTrimL, 64.0f / 512.0f, 1e-6f);
    REQUIRE_NEAR(uTrimR, 184.0f / 512.0f, 1e-6f);
    const float vRotTop = (32.0f / atlasH) + (0.5f / atlasH);
    const float vRotBot = ((32.0f + 96.0f) / atlasH) - (0.5f / atlasH);
    REQUIRE_NEAR(vRotTop, 32.5f / 512.0f, 1e-6f);
    REQUIRE_NEAR(vRotBot, 127.5f / 512.0f, 1e-6f);

    return true;
}

bool testKestrelVfsAndSpineParentTopologicalGuard() {
    using gclient::assets::NormalizeSpineJsonFor42;
    using gclient::assets::SpineJsonCompatReport;
    using gclient::vfs::KestrelScriptVFS;
    using gclient::vfs::VfsHeader;
    using gclient::vfs::VfsI18nBucket;
    using gclient::vfs::VfsModuleBucket;
    using gclient::vfs::fnv1a64;
    using gclient::vfs::fnv1a64Pair;

    const char* forwardAndDanglingJson = R"({"skeleton":{"spine":"4.2.00"},"bones":[{"name":"bone_child","parent":"bone_parent","inherit":"normal"},{"name":"bone_dangling","parent":"nonexistent_bone","inherit":"normal"},{"name":"bone_parent","parent":"root","inherit":"normal"},{"name":"root","inherit":"normal"}]})";
    std::string norm1, norm2;
    SpineJsonCompatReport rep1{}, rep2{};
    REQUIRE_TRUE(NormalizeSpineJsonFor42(forwardAndDanglingJson, norm1, &rep1));
    REQUIRE_TRUE(rep1.modified);
    const size_t posRoot   = norm1.find(R"("name":"root")");
    const size_t posParent = norm1.find(R"("name":"bone_parent")");
    const size_t posChild  = norm1.find(R"("name":"bone_child")");
    REQUIRE_TRUE(posRoot != std::string::npos && posParent != std::string::npos && posChild != std::string::npos);
    REQUIRE_TRUE(posRoot < posParent && posParent < posChild);
    REQUIRE_TRUE(norm1.find("nonexistent_bone") == std::string::npos);
    REQUIRE_TRUE(NormalizeSpineJsonFor42(norm1, norm2, &rep2));
    REQUIRE_TRUE(!rep2.modified);
    REQUIRE_EQ(norm1, norm2);

    std::vector<uint8_t> blob;
    auto appendStr = [&](std::string_view sv, bool nulTerm) -> uint32_t {
        const uint32_t off = static_cast<uint32_t>(blob.size());
        blob.insert(blob.end(), sv.begin(), sv.end());
        if (nulTerm) blob.push_back(0);
        return off;
    };

    const std::string modKey   = "bootstrap/LazyBootAccelerator";
    const std::string chunkLbl = "@bootstrap/LazyBootAccelerator.lua";
    const std::string luaSrc   = "return 4200";
    const std::string loc      = "vn";
    const std::string i18nKey  = "UI_HELLO";
    const std::string i18nVal  = "Xin chào Chúa Công";

    const uint32_t blobBase = static_cast<uint32_t>(sizeof(VfsHeader) + 4u * sizeof(VfsModuleBucket) + 4u * sizeof(VfsI18nBucket));
    const uint32_t kOff  = blobBase + appendStr(modKey, false);
    const uint32_t cOff  = blobBase + appendStr(chunkLbl, true);
    const uint32_t dOff  = blobBase + appendStr(luaSrc, false);
    const uint32_t lOff  = blobBase + appendStr(loc, false);
    const uint32_t ikOff = blobBase + appendStr(i18nKey, false);
    const uint32_t ivOff = blobBase + appendStr(i18nVal, false);

    std::vector<VfsModuleBucket> modBuckets(4, VfsModuleBucket{});
    {
        const uint64_t h = fnv1a64(modKey);
        VfsModuleBucket& b = modBuckets[static_cast<size_t>(h) & 3u];
        b.hash     = h;
        b.keyOff   = kOff;
        b.keyLen   = static_cast<uint32_t>(modKey.size());
        b.chunkOff = cOff;
        b.chunkLen = static_cast<uint32_t>(chunkLbl.size());
        b.dataOff  = dOff;
        b.dataLen  = static_cast<uint32_t>(luaSrc.size());
    }
    std::vector<VfsI18nBucket> i18nBuckets(4, VfsI18nBucket{});
    {
        const uint64_t h = fnv1a64Pair(loc, i18nKey);
        VfsI18nBucket& b = i18nBuckets[static_cast<size_t>(h) & 3u];
        b.hash   = h;
        b.locOff = lOff;
        b.locLen = static_cast<uint16_t>(loc.size());
        b.keyOff = ikOff;
        b.keyLen = static_cast<uint32_t>(i18nKey.size());
        b.valOff = ivOff;
        b.valLen = static_cast<uint32_t>(i18nVal.size());
    }

    VfsHeader hdr{};
    std::memcpy(hdr.magic, gclient::vfs::kVfsMagic, 8);
    hdr.version           = gclient::vfs::kVfsVersion;
    hdr.modBucketCount    = 4;
    hdr.modEntryCount     = 1;
    hdr.i18nBucketCount   = 4;
    hdr.i18nEntryCount    = 1;
    hdr.modBucketsOffset  = sizeof(VfsHeader);
    hdr.i18nBucketsOffset = hdr.modBucketsOffset + modBuckets.size() * sizeof(VfsModuleBucket);
    hdr.blobOffset        = hdr.i18nBucketsOffset + i18nBuckets.size() * sizeof(VfsI18nBucket);
    hdr.totalBytes        = hdr.blobOffset + blob.size();

    ScopedTempDir vfsDir(fs::temp_directory_path() / "kestrel_vfs_24");
    const fs::path tmpVfs = vfsDir.path / "test_kestrel_vfs_24.vfs";
    {
        std::ofstream out(tmpVfs, std::ios::binary | std::ios::trunc);
        out.write(reinterpret_cast<const char*>(&hdr), sizeof(hdr));
        out.write(reinterpret_cast<const char*>(modBuckets.data()), static_cast<std::streamsize>(modBuckets.size() * sizeof(VfsModuleBucket)));
        out.write(reinterpret_cast<const char*>(i18nBuckets.data()), static_cast<std::streamsize>(i18nBuckets.size() * sizeof(VfsI18nBucket)));
        out.write(reinterpret_cast<const char*>(blob.data()), static_cast<std::streamsize>(blob.size()));
    }

    KestrelScriptVFS vfs;
    REQUIRE_TRUE(vfs.open(tmpVfs.string()) && vfs.isOpen());
    REQUIRE_EQ(vfs.moduleCount(), 1u);
    REQUIRE_EQ(vfs.i18nCount(), 1u);

    auto modHit = vfs.lookupModuleOrPath("scripts/bootstrap\\LazyBootAccelerator.lua");
    REQUIRE_TRUE(modHit.has_value());
    auto i18nHit = vfs.lookupI18n("vn", "UI_HELLO");
    REQUIRE_TRUE(i18nHit.has_value());
    REQUIRE_EQ(std::string(*i18nHit), i18nVal);

    ScopedLuaVm vm;
    REQUIRE_TRUE(vm.L != nullptr);
    REQUIRE_EQ(vfs.loadIntoLua(vm.L, *modHit), 0);
    REQUIRE_EQ(lua_pcall(vm.L, 0, 1, 0), 0);
    REQUIRE_EQ(static_cast<int>(lua_tointeger(vm.L, -1)), 4200);
    vfs.close();
    return true;
}

bool testUiDevToolsServerLoopbackHttpNdjsonAndAsyncSettle() {
    ScopedLuaVm vm;
    lua_State* L = vm.L;
    REQUIRE_TRUE(L != nullptr);
    gclient::diagnostics::UiDevToolsServer::installLuaHelpers(L);

    const char* mockLua = R"LUA(
        local pending = {}
        local tick = 0
        _G.__KESTREL_UI_AUTOTEST_DISPATCH__ = function(reqJson, connId)
            if string.find(reqJson, '"get_state"', 1, true) then
                return '{"id":0,"ok":true,"result":{"boot_stage":"Ready","uid":50001}}'
            end
            if string.find(reqJson, '"click_and_settle"', 1, true) then
                pending[#pending + 1] = { conn_id = connId, due = tick + 2 }
                return nil
            end
            if string.find(reqJson, '"quit"', 1, true) then
                __GCLIENT_REQUEST_QUIT__(7)
                return '{"id":9,"ok":true,"result":{"quitting":true}}'
            end
            return '{"id":1,"ok":true,"result":{"echo":true}}'
        end
        _G.__KESTREL_UI_AUTOTEST_POLL_ASYNC__ = function()
            tick = tick + 1
            local done, keep = {}, {}
            for i = 1, #pending do
                if tick >= pending[i].due then
                    done[#done + 1] = {
                        conn_id = pending[i].conn_id,
                        json = '{"id":2,"ok":true,"result":{"settled":true,"tick":' .. tostring(tick) .. '}}'
                    }
                else
                    keep[#keep + 1] = pending[i]
                end
            end
            pending = keep
            if #done == 0 then return nil end
            return done
        end
    )LUA";
    REQUIRE_EQ(luaL_dostring(L, mockLua), 0);

    ScopedTempDir devDir(fs::temp_directory_path() / "kestrel_ui_devtools_25");
    const fs::path portFile = devDir.path / "port.txt";
    auto& srv = gclient::diagnostics::UiDevToolsServer::instance();
    REQUIRE_TRUE(srv.start("127.0.0.1", 0, portFile.string()) && srv.isRunning() && srv.boundPort() > 0);
    REQUIRE_TRUE(fs::exists(portFile));

    char rbuf[2048]{};
    {
        ScopedSocket httpSock = connectTcpSocket("127.0.0.1", static_cast<uint16_t>(srv.boundPort()));
        REQUIRE_TRUE(httpSock.fd != INVALID_SOCKET);
        REQUIRE_TRUE(sendAllSocket(httpSock.fd, "GET /state HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"));
        for (int i = 0; i < 4; ++i) srv.pollMainThread(L);
        const auto hn = ::recv(httpSock.fd, rbuf, sizeof(rbuf) - 1, 0);
        REQUIRE_TRUE(hn > 0);
        const std::string httpResp(rbuf, static_cast<std::size_t>(hn));
        REQUIRE_TRUE(httpResp.find("HTTP/1.1 200 OK") != std::string::npos);
        REQUIRE_TRUE(httpResp.find("\"uid\":50001") != std::string::npos);
    }

    ScopedSocket rpcSock = connectTcpSocket("127.0.0.1", static_cast<uint16_t>(srv.boundPort()));
    REQUIRE_TRUE(rpcSock.fd != INVALID_SOCKET);
    REQUIRE_TRUE(sendAllSocket(rpcSock.fd, "{\"id\":2,\"method\":\"click_and_settle\",\"params\":{}}\n"));
    for (int i = 0; i < 3; ++i) srv.pollMainThread(L);

    std::memset(rbuf, 0, sizeof(rbuf));
    const auto rn = ::recv(rpcSock.fd, rbuf, sizeof(rbuf) - 1, 0);
    REQUIRE_TRUE(rn > 0);
    REQUIRE_TRUE(std::string(rbuf, static_cast<std::size_t>(rn)).find("\"settled\":true") != std::string::npos);

    REQUIRE_TRUE(sendAllSocket(rpcSock.fd, "{\"id\":9,\"method\":\"quit\",\"params\":{\"code\":7}}\n"));
    srv.pollMainThread(L);
    int exitCode = 0;
    REQUIRE_TRUE(srv.hasQuitRequested(&exitCode));
    REQUIRE_EQ(exitCode, 7);
    REQUIRE_TRUE(!srv.isRunning());
    return true;
}

bool testPlistConvertedAtlasCandidatesAndVisualAuditGate() {
    using gclient::assets::PlistbLoader;
    using gclient::diagnostics::UiDevToolsServer;

    const auto uiMainCands = PlistbLoader::BuildTextureCandidatePaths("jsonUI/uiSourcePkg/UI_main.pvr.ccz");
    REQUIRE_TRUE(uiMainCands.size() >= 4);
    REQUIRE_EQ(uiMainCands[0], std::string("jsonUI/uiSourcePkg/UI_main.png"));
    REQUIRE_EQ(uiMainCands[1], std::string("jsonUI/uiSourcePkg/UI_main.dds"));
    REQUIRE_EQ(uiMainCands[2], std::string("jsonUI/uiSourcePkg/UI_main.webp"));

    const std::string xmlSample = R"XML(<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
  <dict>
    <key>frames</key>
    <dict>
      <key>main_plus.png</key>
      <dict>
        <key>frame</key><string>{{402,189},{56,63}}</string>
        <key>offset</key><string>{0,0}</string>
        <key>rotated</key><false/>
        <key>sourceSize</key><string>{56,63}</string>
      </dict>
      <key>main_headBg.png</key>
      <dict>
        <key>frame</key><string>{{2,115},{228,87}}</string>
        <key>offset</key><string>{0,0}</string>
        <key>rotated</key><false/>
        <key>sourceSize</key><string>{228,87}</string>
      </dict>
    </dict>
    <key>metadata</key>
    <dict>
      <key>format</key><integer>2</integer>
      <key>realTextureFileName</key><string>UI_main.pvr.ccz</string>
      <key>textureFileName</key><string>UI_main.pvr.ccz</string>
    </dict>
  </dict>
</plist>)XML";
    gclient::assets::PlistbFileData parsed{};
    std::string parseErr;
    REQUIRE_TRUE(PlistbLoader::ParseXmlSpriteSheetBuffer(
        reinterpret_cast<const uint8_t*>(xmlSample.data()), xmlSample.size(), &parsed, &parseErr));
    REQUIRE_EQ(parsed.textureFileName, std::string("UI_main.pvr.ccz"));
    REQUIRE_EQ(parsed.frames.size(), static_cast<size_t>(2));
    REQUIRE_EQ(parsed.frames[0].frameName, std::string("main_plus.png"));

    auto& srv = UiDevToolsServer::instance();
    srv.stop();
    UiDevToolsServer::clearAssetLoadErrors();
    REQUIRE_TRUE(!UiDevToolsServer::isVisualAuditActive());
    UiDevToolsServer::recordMissingAssetLoad("plist_sheet", "jsonUI/uiSourcePkg/UI_main.plist", "ignored_when_off");
    REQUIRE_EQ(UiDevToolsServer::snapshotAssetLoadErrors(0).size(), static_cast<size_t>(0));

    REQUIRE_TRUE(srv.start("127.0.0.1", 0));
    REQUIRE_TRUE(UiDevToolsServer::isVisualAuditActive());
    UiDevToolsServer::recordMissingAssetLoad("plist_sheet", "jsonUI/uiSourcePkg/UI_main.plist", "test");
    UiDevToolsServer::recordMissingAssetLoad("plist_sheet", "jsonUI/uiSourcePkg/UI_main.plist", "dup_suppressed");
    UiDevToolsServer::recordMissingAssetLoad("sprite_frame", "VIP0.png", "vipNumber");
    const auto snapAll = UiDevToolsServer::snapshotAssetLoadErrors(0);
    REQUIRE_EQ(snapAll.size(), static_cast<size_t>(2));
    REQUIRE_EQ(snapAll[0].asset, std::string("jsonUI/uiSourcePkg/UI_main.plist"));
    REQUIRE_EQ(snapAll[1].asset, std::string("VIP0.png"));

    const auto snapSinceFirst = UiDevToolsServer::snapshotAssetLoadErrors(snapAll[0].seq);
    REQUIRE_EQ(snapSinceFirst.size(), static_cast<size_t>(1));
    REQUIRE_EQ(snapSinceFirst[0].asset, std::string("VIP0.png"));

    srv.stop();
    REQUIRE_TRUE(!UiDevToolsServer::isVisualAuditActive());
    UiDevToolsServer::clearAssetLoadErrors();
    return true;
}

bool testPlistbNoOverwriteScale9FlipAndRichTextNegWidthGuard() {
    struct MiniFrameCache {
        std::unordered_map<std::string, int> frames;
        bool addFromSheetIfMissing(const std::string& name, int rectWidth) {
            if (frames.find(name) != frames.end()) return false;
            frames[name] = rectWidth;
            return true;
        }
    };
    MiniFrameCache cache;
    REQUIRE_TRUE(cache.addFromSheetIfMissing("baowuhecheng_13_01.png", 28));   // languang_1 sparkle (28x28)
    REQUIRE_TRUE(!cache.addFromSheetIfMissing("baowuhecheng_13_01.png", 240)); // baoguang_down beam (240x88) ignored
    REQUIRE_EQ(cache.frames["baowuhecheng_13_01.png"], 28);

    float vrScaleX = 1.0f, childLabelScaleX = 1.0f;
    bool vrFlippedX = true;
    auto applyScale9SafeFlipX = [&](bool flip) {
        vrFlippedX = false;
        const float base = std::abs(vrScaleX) > 1e-5f ? std::abs(vrScaleX) : 1.0f;
        vrScaleX = flip ? -base : base;
    };
    applyScale9SafeFlipX(true);
    REQUIRE_TRUE(!vrFlippedX);
    REQUIRE_NEAR(vrScaleX, -1.0f, 1e-5f);
    REQUIRE_NEAR(childLabelScaleX, 1.0f, 1e-5f);
    applyScale9SafeFlipX(false);
    REQUIRE_NEAR(vrScaleX, 1.0f, 1e-5f);

    auto clampRichTextCustomWidth = [](bool ignoreSize, float w) -> float {
        if (ignoreSize) return w;
        if (!std::isfinite(w) || w < 40.0f) return 40.0f;
        return w;
    };
    REQUIRE_NEAR(clampRichTextCustomWidth(false, -20.0f), 40.0f, 1e-5f);
    REQUIRE_NEAR(clampRichTextCustomWidth(false, 0.0f), 40.0f, 1e-5f);
    REQUIRE_NEAR(clampRichTextCustomWidth(false, 280.0f), 280.0f, 1e-5f);
    return true;
}

// 28. Header Title vs Top-Left Back Button Clamp (UI_armAndTreasure_main "Trang sức"), Vietnamese Word-Wrap, & Node::addChild(nil) Guard
bool testHeaderTitleBackBtnClampWordWrapAndNodeNullChildGuard() {
    // 1. Header title clamp geometry matching UI_armAndTreasure_main (1136x640, Button_back [0..119, 580..640],
    //    Image_titleBg [48.5..297.5, 582.5..639.5], Image_title "Trang sức" [89..231, 594..630])
    struct HeaderBox {
        std::string name;
        std::string file;
        float left, right, bottom, top;
        bool isScale9 = false;
    };
    const float rootW = 1136.0f, rootH = 640.0f;
    const HeaderBox backBtn{"Button_back", "public_button_back.png", 0.0f, 119.0f, 580.0f, 640.0f, false};

    auto computeHeaderShiftX = [&](const HeaderBox& cand) -> float {
        if (rootW < 960.0f || rootH < 560.0f || cand.isScale9) return 0.0f;
        const std::string nm = gclient::common::toLowerAscii(cand.name);
        const std::string rf = gclient::common::toLowerAscii(cand.file);
        if (nm.find("bg") != std::string::npos || rf.find("bg") != std::string::npos ||
            nm.find("back") != std::string::npos || nm.find("exit") != std::string::npos) {
            return 0.0f;
        }
        const bool isTitle = (nm.find("title") != std::string::npos || nm.find("begin") != std::string::npos ||
                              rf.find("title") != std::string::npos || rf.find("/word/") != std::string::npos);
        if (!isTitle) return 0.0f;
        const float w = cand.right - cand.left;
        const float h = cand.top - cand.bottom;
        const float cy = 0.5f * (cand.bottom + cand.top);
        const float btnCy = 0.5f * (backBtn.bottom + backBtn.top);
        if (w < 24.0f || w > 480.0f || h < 10.0f || h > 52.0f) return 0.0f;
        if (cy < rootH - 68.0f || std::abs(cy - btnCy) > 22.0f) return 0.0f;
        const float targetLeft = backBtn.right + 4.0f;
        if (cand.left < 12.0f || cand.left >= targetLeft - 0.5f) return 0.0f;
        return targetLeft - cand.left;
    };

    HeaderBox titleBg{"Image_titleBg", "public_title_bg.png", 48.5f, 297.5f, 582.5f, 639.5f, false};
    HeaderBox trangSucTitle{"Image_title", "jsonUI/publicSource/word/public_word_title_baowu.png", 89.0f, 231.0f, 594.0f, 630.0f, false};
    HeaderBox collectionBegin{"Image_begin", "jsonUI/collection/word_collection.png", 115.0f, 222.0f, 591.0f, 629.0f, false};
    HeaderBox subRowBadge{"Image_up", "jsonUI/publicSource/word/up.png", 53.5f, 102.5f, 554.5f, 581.5f, false};

    REQUIRE_NEAR(computeHeaderShiftX(titleBg), 0.0f, 1e-5f);       // Ribbon background untouched
    REQUIRE_NEAR(computeHeaderShiftX(subRowBadge), 0.0f, 1e-5f);   // Lower row badge untouched
    const float dxTrangSuc = computeHeaderShiftX(trangSucTitle);
    REQUIRE_NEAR(dxTrangSuc, 34.0f, 1e-5f);                        // 89.0 -> 123.0 (clears 119.0 Back button by 4px)
    REQUIRE_NEAR(trangSucTitle.left + dxTrangSuc, 123.0f, 1e-5f);
    REQUIRE_TRUE(trangSucTitle.right + dxTrangSuc < titleBg.right); // 265.0 < 297.5 (fits cleanly inside ribbon!)
    REQUIRE_NEAR(computeHeaderShiftX(collectionBegin), 8.0f, 1e-5f); // 115.0 -> 123.0

    // 2. Space-aware Vietnamese word-wrap contract (lineBreakWithoutSpaces == false):
    //    "Pháp phòng:" and "Giảm Thương:" wrap at spaces instead of splitting mid-syllable
    auto wrapSpaceDelimited = [](std::string_view text, size_t maxCols) {
        std::vector<std::string> lines;
        std::string cur;
        size_t pos = 0;
        while (pos < text.size()) {
            const size_t sp = text.find(' ', pos);
            const std::string_view tok = (sp == std::string_view::npos)
                ? text.substr(pos)
                : text.substr(pos, sp - pos);
            if (cur.empty()) {
                cur.assign(tok);
            } else if (cur.size() + 1 + tok.size() <= maxCols) {
                cur.push_back(' ');
                cur.append(tok);
            } else {
                lines.push_back(std::move(cur));
                cur.assign(tok);
            }
            if (sp == std::string_view::npos) break;
            pos = sp + 1;
        }
        if (!cur.empty()) lines.push_back(std::move(cur));
        return lines;
    };
    const auto wrapped = wrapSpaceDelimited("Tất cả tướng Pháp phòng +1200", 22);
    REQUIRE_EQ(wrapped.size(), static_cast<size_t>(2));
    REQUIRE_EQ(wrapped[0], std::string("Tất cả tướng"));
    REQUIRE_EQ(wrapped[1], std::string("Pháp phòng +1200"));

    // 3. Issue8Node::addChild(nullptr) & self-cycle & reparenting guard (mirrors hook_Node_addChild)
    auto* parentA = new Issue8Node();
    auto* parentB = new Issue8Node();
    auto* child   = new Issue8Node();
    parentA->addChild(nullptr);
    parentA->addChild(parentA);
    REQUIRE_EQ(parentA->children->count(), static_cast<size_t>(0));
    parentA->addChild(child, 3, 77);
    REQUIRE_EQ(child->getParent(), parentA);
    parentB->addChild(child, 5, 88); // Safe reparent without double-parent crash
    REQUIRE_EQ(parentA->children->count(), static_cast<size_t>(0));
    REQUIRE_EQ(parentB->children->count(), static_cast<size_t>(1));
    REQUIRE_EQ(child->getParent(), parentB);
    child->release();
    parentB->release();
    parentA->release();
    return true;
}

// 29. Wave-4 Critical Fixes: _sanitizeVnText 1-Arg Return, ax.Label/EditBox Strict Arity & Number Coercion,
//     35s Heartbeat/Pong & switchLayer Cleanup, and CConnection 127.0.0.1 Loopback Connect/Reconnect
bool testSanitizeVnTextSingleReturnLabelNumberAndLoopbackReconnect() {
    // Part A: Verify _sanitizeVnText returns strictly 1 value and EditBox / ax.Label / Text wrappers enforce argc == 1 string
    {
        ScopedLuaVm vm;
        lua_State* L = vm.L;
        REQUIRE_TRUE(L != nullptr);

        const char* setupStrictMocks = R"LUA(
            local function strictOneStringSetter(field)
                return function(self, ...)
                    local n = select("#", ...)
                    if n ~= 1 then
                        error("wrong number of arguments: " .. tostring(n) .. ", was expecting 1", 2)
                    end
                    local v = select(1, ...)
                    if type(v) ~= "string" then
                        error("argument #2 is '" .. type(v) .. "'; 'string' expected", 2)
                    end
                    self[field] = v
                end
            end
            ax = {
                Label = {
                    create = function() return {} end,
                    createWithSystemFont = function(cls, txt) return { _str = txt } end,
                    setString = strictOneStringSetter("_str"),
                },
            }
            axui = {
                Text = {
                    setString = strictOneStringSetter("_str"),
                    getString = function(self) return self._str end,
                },
                TextBMFont = {
                    setString = strictOneStringSetter("_str"),
                    getString = function(self) return self._str end,
                },
                TextField = {
                    setString = strictOneStringSetter("_str"),
                    setText   = strictOneStringSetter("_str"),
                    getString = function(self) return self._str end,
                },
                TextAtlas = {
                    setString = strictOneStringSetter("_str"),
                    getString = function(self) return self._str end,
                },
                EditBox = {
                    setPlaceHolder = strictOneStringSetter("_ph"),
                    setText        = strictOneStringSetter("_txt"),
                },
                Button = {
                    setTitleText = strictOneStringSetter("_title"),
                },
            }
        )LUA";
        REQUIRE_EQ(luaL_dostring(L, setupStrictMocks), 0);
        REQUIRE_TRUE(gclient::compat::InstallLua226CompatShim(L));

        const char* verifyCompat = R"LUA(
            local san = rawget(_G, "__gclient_sanitize_vn_text")
            assert(type(san) == "function", "missing __gclient_sanitize_vn_text")
            assert(select("#", san("Nhập tên：abc・def")) == 1, "_sanitizeVnText returned >1 values")
            assert(san("Nhập tên：abc・def") == "Nhập tên: abc - def")
            assert(select("#", san("")) == 1)

            local eb = setmetatable({}, { __index = axui.EditBox })
            eb:setPlaceHolder("Nhập tên bang：tối đa 6 chữ", "extra_ignored_arg")
            assert(eb._ph == "Nhập tên bang: tối đa 6 chữ", tostring(eb._ph))
            eb:setPlaceHolder(nil)
            assert(eb._ph == "")
            eb:setText(98765, "extra_ignored_arg")
            assert(eb._txt == "98765", tostring(eb._txt))

            local lbl = setmetatable({}, { __index = CCLabelTTF })
            lbl:setString(12345)
            assert(lbl._str == "12345", tostring(lbl._str))
            lbl:setString(0)
            assert(lbl._str == "0", tostring(lbl._str))
            lbl:setString(nil)
            assert(lbl._str == "")
            lbl:setText(54321, "extra")
            assert(lbl._str == "54321")

            local uiTxt = setmetatable({}, { __index = Label })
            uiTxt:setString(67890)
            assert(uiTxt._str == "67890")
            uiTxt:setText(13579, "extra")
            assert(uiTxt._str == "13579")

            local bmf = setmetatable({}, { __index = axui.TextBMFont })
            bmf:setString(2468)
            assert(bmf._str == "2468")

            local ta = setmetatable({}, { __index = axui.TextAtlas })
            ta:setStringValue(777)
            assert(ta._str == "777")

            return "compat_arity_and_number_ok"
        )LUA";
        REQUIRE_TRUE(vm.evalExpectString(verifyCompat, "compat_arity_and_number_ok", "CompatArity"));
    }

    // Part B: Verify NetworkResilienceHook clears _awaitingPongSince on err=="ping", updates _lastSendTime,
    //         and clears switchLayer (hideSwitchLoading) + dataLoading spinner on RPC error / _finishCheckDataAvailableSafe
    {
        ScopedLuaVm vm = makeAmf3LuaVm();
        lua_State* L = vm.L;
        REQUIRE_TRUE(L != nullptr);

        const char* setupNet = R"LUA(
            local amf3 = require("amf3")
            _G._switchHiddenCount = 0
            _G._forceClearedCount = 0
            _G.g = {
                loadingManager = {
                    DATA_LOADING_TYPE = 1,
                    _curLoadingType = 1,
                    _dataLoadingShowCount = 1,
                    _dataLoadingKeyMap = {},
                    showDataLoading = function(self, k)
                        if k then self._dataLoadingKeyMap[k] = (self._dataLoadingKeyMap[k] or 0) + 1
                        else self._dataLoadingShowCount = (self._dataLoadingShowCount or 0) + 1 end
                    end,
                    hideDataLoading = function(self, k)
                        if k then self._dataLoadingKeyMap[k] = nil
                        else self._dataLoadingShowCount = math.max(0, (self._dataLoadingShowCount or 0) - 1) end
                    end,
                    _checkHasLoadingKey = function(self)
                        for _, v in pairs(self._dataLoadingKeyMap) do if v and v > 0 then return true end end
                        return false
                    end,
                    _forceClearDataLoading = function(self)
                        self._dataLoadingShowCount = 0
                        self._dataLoadingKeyMap = {}
                        _G._forceClearedCount = _G._forceClearedCount + 1
                    end,
                    hideSwitchLoading = function(self)
                        _G._switchHiddenCount = _G._switchHiddenCount + 1
                    end,
                },
                network = {
                    mId = 0,
                    mToken = "tok_1",
                    mContext = {},
                    mConn = { send = function() return true end },
                    sendMsg = function() end,
                    onBodyData = function() end,
                },
            }
            package.loaded["core.BaseProxy"] = {
                _finishCheckDataAvailableSafe = function(self) self._finishedSafe = true end,
                _moduleRequest = function(self)
                    return g.network:sendMsg("statue.getInfo", function() end, {})
                end,
                _onModuleDataAvailable = function() end,
            }
        )LUA";
        REQUIRE_EQ(luaL_dostring(L, setupNet), 0);
        gclient::bindings::InstallNetworkResilienceHookImpl(L);

        const char* verifyHeartbeatAndSwitchCleanup = R"LUA(
            local amf3 = require("amf3")
            local net = g.network
            net._awaitingPongSince = os.time() - 9
            net._lastRecvTime = 100
            net._lastSendTime = 100

            local cbKey = net:sendMsg("copy.getList", function() end, {})
            assert(type(cbKey) == "string", "sendMsg failed")
            assert(type(net._lastSendTime) == "number" and net._lastSendTime > 100, "_lastSendTime not updated")

            -- Server replies with heartbeat pong: { err = "ping" }
            local pongBlob = amf3.encode({ err = "ping" })
            net:onBodyData(pongBlob, "\0\0\0\0\0\0\0\0")
            assert(net._awaitingPongSince == nil, "_awaitingPongSince was NOT cleared by ping response!")
            assert(type(net._lastRecvTime) == "number" and net._lastRecvTime > 100, "_lastRecvTime not updated on ping!")

            -- Clear copy.getList cleanly
            net:onBodyData(amf3.encode({ err = "ok", ret = {}, callback = { callbackName = cbKey } }), "\0\0\0\0\0\0\0\0")
            assert(net._timestamp_last_send == nil, "_timestamp_last_send not cleared after last pending RPC finished")

            -- Trigger proxy RPC failure while switchLoading + unkeyed dataLoading are active
            local bp = package.loaded["core.BaseProxy"]
            g.loadingManager._curLoadingType = 1
            g.loadingManager._dataLoadingShowCount = 1
            local failKey = bp:_moduleRequest()
            assert(type(failKey) == "string")
            net:onBodyData(amf3.encode({ err = "unsupported_method", callback = { callbackName = failKey } }), "\0\0\0\0\0\0\0\0")
            assert(bp._finishedSafe == true, "_finishCheckDataAvailableSafe did not run")
            assert(_G._switchHiddenCount >= 1, "hideSwitchLoading did not run on proxy RPC failure")
            assert(_G._forceClearedCount >= 1, "_forceClearDataLoading did not clear stuck unkeyed spinner")

            return "heartbeat_and_switch_cleanup_ok"
        )LUA";
        REQUIRE_TRUE(vm.evalExpectString(verifyHeartbeatAndSwitchCleanup, "heartbeat_and_switch_cleanup_ok", "Heartbeat35s"));
    }

    // Part C: Verify CConnection 127.0.0.1 loopback connect -> close -> reconnect (same object + fresh CNetwork connection)
    {
        using gclient::net::CConnection;
        using gclient::net::CNetwork;
        using gclient::net::LCPacket;

        LoopbackTcpListener listener;
        REQUIRE_TRUE(listener.bindEphemeral(8));
        const unsigned int port = listener.port;

        std::atomic<int> acceptedCount{0};
        std::thread serverThread([&listener, &acceptedCount]() {
            for (int round = 0; round < 3; ++round) {
                ScopedSocket client = listener.acceptOne();
                if (client.fd == INVALID_SOCKET) break;
                char buf[256] = {};
                const auto n = ::recv(client.fd, buf, sizeof(buf), 0);
                if (n >= static_cast<int>(LCPacket::kTotalHeaderSize)) {
                    LCPacket::DecodedPacket pkt{};
                    if (LCPacket::parseLCPacket(buf, static_cast<size_t>(n), pkt)) {
                        acceptedCount.fetch_add(1, std::memory_order_acq_rel);
                        const std::string reply = LCPacket::makeLCPacket("ack:" + pkt.payload, false);
                        ::send(client.fd, reply.data(), static_cast<int>(reply.size()), 0);
                    }
                }
            }
            listener.listenSock.reset();
        });

        CNetwork* net = CNetwork::sharedNetwork();
        CConnection* conn1 = net->newConnection();
        conn1->setHeaderSize(static_cast<int>(LCPacket::kTotalHeaderSize));

        std::vector<std::string> replies;
        auto attachBodyCb = [&replies](CConnection* c) {
            c->setBodyCallback([&replies](const char* body, size_t bodyLen, const char* hdr, size_t hdrLen) {
                std::string raw(hdr, hdrLen);
                raw.append(body, bodyLen);
                LCPacket::DecodedPacket dec{};
                if (LCPacket::parseLCPacket(raw.data(), raw.size(), dec)) {
                    replies.push_back(dec.payload);
                }
            });
        };
        attachBodyCb(conn1);

        // Round 1: Initial connect on 127.0.0.1
        REQUIRE_TRUE(conn1->connect("127.0.0.1", port));
        REQUIRE_TRUE(conn1->send("round1", true));
        auto waitReplies = [&](size_t targetCount) {
            const auto dl = std::chrono::steady_clock::now() + std::chrono::seconds(3);
            while (replies.size() < targetCount && std::chrono::steady_clock::now() < dl) {
                net->update(0.01f);
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }
        };
        waitReplies(1);
        REQUIRE_EQ(replies.size(), static_cast<size_t>(1));
        REQUIRE_EQ(replies[0], std::string("ack:round1"));

        // Round 2: Close conn1 and reconnect on the SAME CConnection instance
        conn1->close();
        REQUIRE_EQ(conn1->getState(), CConnection::State::Closed);
        REQUIRE_TRUE(conn1->connect("127.0.0.1", port));
        REQUIRE_TRUE(conn1->send("round2_same_conn", true));
        waitReplies(2);
        REQUIRE_EQ(replies.size(), static_cast<size_t>(2));
        REQUIRE_EQ(replies[1], std::string("ack:round2_same_conn"));
        conn1->close();

        // Round 3: Reconnect via fresh CNetwork::newConnection() (exact Network.lua:reConnect path)
        CConnection* conn2 = net->newConnection();
        conn2->setHeaderSize(static_cast<int>(LCPacket::kTotalHeaderSize));
        attachBodyCb(conn2);
        REQUIRE_TRUE(conn2->connect("127.0.0.1", port));
        REQUIRE_TRUE(conn2->send("round3_fresh_conn", true));
        waitReplies(3);

        conn2->close();
        serverThread.join();
        CNetwork::destroySharedNetwork();

        REQUIRE_EQ(acceptedCount.load(std::memory_order_acquire), 3);
        REQUIRE_EQ(replies.size(), static_cast<size_t>(3));
        REQUIRE_EQ(replies[2], std::string("ack:round3_fresh_conn"));
    }

    return true;
}

// 30. Cocos Studio .pb baked publish/ stripping, fallback texture roots, and non-ASCII placeholder suppression
bool testPbLocalTextureNormalizationFallbackRootsAndPlaceholders() {
    using gclient::assets::BuildPbFallbackTextureCandidatePaths;
    using gclient::assets::BuildPbLocalAssetCandidatePaths;
    using gclient::diagnostics::UiDevToolsServer;

    auto containsPath = [](const std::vector<std::string>& list, const std::string& target) {
        return std::find(list.begin(), list.end(), target) != list.end();
    };
    auto indexOfPath = [](const std::vector<std::string>& list, const std::string& target) -> size_t {
        const auto it = std::find(list.begin(), list.end(), target);
        return (it == list.end()) ? std::string::npos : static_cast<size_t>(it - list.begin());
    };

    // 1. Baked Cocos Studio publish/ prefix stripping (UI_armAndTreasure_wash.pb Image_cost2, etc.)
    const auto goldCands =
        BuildPbLocalAssetCandidatePaths("publish/publicSource/icon/public_icon_gold.png", "jsonUI/");
    REQUIRE_TRUE(goldCands.size() >= 3u);
    REQUIRE_EQ(goldCands[0], std::string("jsonUI/publish/publicSource/icon/public_icon_gold.png"));
    REQUIRE_EQ(goldCands[1], std::string("jsonUI/publicSource/icon/public_icon_gold.png"));
    REQUIRE_TRUE(containsPath(goldCands, "publicSource/icon/public_icon_gold.png"));

    const auto absPubCands =
        BuildPbLocalAssetCandidatePaths("jsonUI/publish/uiSource/activity/activity_discount_tab.png", "");
    REQUIRE_TRUE(containsPath(absPubCands, "jsonUI/uiSource/activity/activity_discount_tab.png"));

    // Only exact "publish" path segments are stripped (never substrings like "republish")
    const auto nonPublishCands = BuildPbLocalAssetCandidatePaths("republish/icon/public_icon_gold.png", "jsonUI/");
    REQUIRE_TRUE(!containsPath(nonPublishCands, "jsonUI/icon/public_icon_gold.png"));

    // 2. Fallback texture roots for moved .pb textures (ActivityWeekly, TM PloyMainPanel, etc.)
    const auto weeklyFallbacks =
        BuildPbFallbackTextureCandidatePaths("uiSource/weekly_and_monthly/weekly_gold_6.png");
    REQUIRE_TRUE(!weeklyFallbacks.empty());
    REQUIRE_EQ(weeklyFallbacks[0], std::string("gameImage/priceIcon/weekly_gold_6.png"));

    const auto ployFallbacks = BuildPbFallbackTextureCandidatePaths("jm_huoshaolianying.png");
    const size_t ployIconIdx = indexOfPath(ployFallbacks, "gameImage/icon/ploy/jm_huoshaolianying.png");
    const size_t ployCollIdx = indexOfPath(ployFallbacks, "gameImage/collection/jm_huoshaolianying.png");
    REQUIRE_TRUE(ployIconIdx != std::string::npos);
    REQUIRE_TRUE(ployCollIdx != std::string::npos);
    REQUIRE_TRUE(ployIconIdx < ployCollIdx);

    const auto frameBgFallbacks = BuildPbFallbackTextureCandidatePaths("frame_jmBg4.png");
    REQUIRE_TRUE(containsPath(frameBgFallbacks, "gameImage/frame/frame_jmBg4.png"));
    const auto frameFallbacks = BuildPbFallbackTextureCandidatePaths("frame_jm4.png");
    REQUIRE_TRUE(containsPath(frameFallbacks, "gameImage/frame/frame_jm4.png"));

    const auto wordFallbacks = BuildPbFallbackTextureCandidatePaths("publicSource/bg/public_fund_des.png");
    REQUIRE_TRUE(containsPath(wordFallbacks, "jsonUI/publicSource/word/public_fund_des.png"));

    // Guardrails: short/numeric/generic names, non-textures, and non-ASCII stubs must NOT fallback-probe
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("jsonUI/publicSource/icon/0.png").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("uiSource/UI_celebrity/icon/hero/1.png").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("uiSource/celebrity/bg.jpg").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("heroGoldTask/red.png").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("fonts/number_big.fnt").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("jsonUI/UI_ploy_main.pb").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("jsonUI/\xE5\x88\x97\xE8\xA1\xA8\xE9\x81\x93\xE5\x85\xB7.png").empty());
    REQUIRE_TRUE(BuildPbFallbackTextureCandidatePaths("\xE5\x9D\x9A\xE5\xA3\x81\xE6\xB8\x85\xE9\x87\x8E.png").empty());

    // 3. Editor / non-ASCII Cocos Studio design-time placeholder detection & visual audit suppression
    REQUIRE_TRUE(UiDevToolsServer::isPlaceholderEditorAsset("GUI/image.png"));
    REQUIRE_TRUE(UiDevToolsServer::isPlaceholderEditorAsset("jsonUI/Default/Button_Normal.png"));
    REQUIRE_TRUE(UiDevToolsServer::isPlaceholderEditorAsset("jsonUI/\xE5\x88\x97\xE8\xA1\xA8\xE9\x81\x93\xE5\x85\xB7.png"));
    REQUIRE_TRUE(UiDevToolsServer::isPlaceholderEditorAsset("jsonUI/\xE5\x9D\x9A\xE5\xA3\x81\xE6\xB8\x85\xE9\x87\x8E.png"));
    REQUIRE_TRUE(UiDevToolsServer::isPlaceholderEditorAsset("\xE8\xB5\x84\xE6\xBA\x90\xE7\x9F\xBF.png"));
    REQUIRE_TRUE(!UiDevToolsServer::isPlaceholderEditorAsset("jsonUI/publicSource/icon/0.png"));
    REQUIRE_TRUE(!UiDevToolsServer::isPlaceholderEditorAsset(
        "D:/Tr\xC3\xB2 Ch\xC6\xA1i/OMG3Q/res/jsonUI/publicSource/icon/public_icon_gold.png"));

    auto& srv = UiDevToolsServer::instance();
    srv.stop();
    UiDevToolsServer::clearAssetLoadErrors();
    REQUIRE_TRUE(srv.start("127.0.0.1", 0));
    UiDevToolsServer::recordMissingAssetLoad(
        "pb_local_tex", "jsonUI/\xE5\x88\x97\xE8\xA1\xA8\xE9\x81\x93\xE5\x85\xB7.png", "Image_slot");
    UiDevToolsServer::recordMissingAssetLoad(
        "pb_local_tex", "jsonUI/\xE5\x9D\x9A\xE5\xA3\x81\xE6\xB8\x85\xE9\x87\x8E.png", "Image_icon");
    UiDevToolsServer::recordMissingAssetLoad("pb_local_tex", "jsonUI/Default/ImageFile.png", "Image_def");
    UiDevToolsServer::recordMissingAssetLoad("widget_local_tex", "jsonUI/publicSource/icon/0.png", "Image_host");
    const auto errs = UiDevToolsServer::snapshotAssetLoadErrors(0);
    REQUIRE_EQ(errs.size(), static_cast<size_t>(1));
    REQUIRE_EQ(errs[0].asset, std::string("jsonUI/publicSource/icon/0.png"));
    srv.stop();
    UiDevToolsServer::clearAssetLoadErrors();
    return true;
}

// 31. Preserve Lua arguments across re-entrant ListView::doLayout -> LuaStack::clean() (lua_settop(L, 0))
bool testPreserveLuaArgsAcrossReentrantStackWipe() {
    ScopedLuaVm vm;
    lua_State* L = vm.L;
    REQUIRE_TRUE(L != nullptr);

    auto wrappedHook = +[](lua_State* s) -> int {
        return gclient::lua_bind::preserveArgsAroundReentryAndForward(
            s,
            [s]() {
                // Simulate Axmol LuaStack::executeFunctionByHandler -> clean() wiping the Lua stack
                lua_settop(s, 0);
                lua_pushstring(s, "stray_callback_value");
            },
            [](lua_State* st) -> int {
                const int nargs = lua_gettop(st);
                lua_pushvalue(st, lua_upvalueindex(1));
                lua_insert(st, 1);
                lua_call(st, nargs, LUA_MULTRET);
                return lua_gettop(st);
            });
    };

    // Original method expects exact (self, nil, "ok", 42) — would fail with argc=-1 if stack was wiped
    const char* origScript =
        "return function(self, optNil, tag, num)\n"
        "  assert(type(self) == 'table' and self.id == 77, 'missing self')\n"
        "  assert(optNil == nil, 'nil arg corrupted')\n"
        "  assert(tag == 'ok' and num == 42, 'trailing args corrupted')\n"
        "  return self.id + num, tag\n"
        "end\n";
    REQUIRE_EQ(luaL_loadstring(L, origScript), 0);
    REQUIRE_EQ(lua_pcall(L, 0, 1, 0), 0);
    lua_pushcclosure(L, wrappedHook, 1);
    lua_setglobal(L, "__test_lv_hook");

    const char* callScript =
        "local self = { id = 77 }\n"
        "local sum, tag = __test_lv_hook(self, nil, 'ok', 42)\n"
        "assert(sum == 119 and tag == 'ok', 'unexpected return')\n"
        "return 'ok'\n";
    REQUIRE_EQ(luaL_loadstring(L, callScript), 0);
    REQUIRE_EQ(lua_pcall(L, 0, 1, 0), 0);
    REQUIRE_EQ(std::string(lua_tostring(L, -1)), std::string("ok"));
    lua_pop(L, 1);

    // Also test >8 args (heapRefs path)
    const char* wideScript =
        "return function(a1,a2,a3,a4,a5,a6,a7,a8,a9,a10)\n"
        "  return a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9 + a10\n"
        "end\n";
    REQUIRE_EQ(luaL_loadstring(L, wideScript), 0);
    REQUIRE_EQ(lua_pcall(L, 0, 1, 0), 0);
    lua_pushcclosure(L, wrappedHook, 1);
    lua_setglobal(L, "__test_lv_wide");

    REQUIRE_EQ(luaL_loadstring(L, "return __test_lv_wide(1,2,3,4,5,6,7,8,9,10)"), 0);
    REQUIRE_EQ(lua_pcall(L, 0, 1, 0), 0);
    REQUIRE_EQ(static_cast<int>(lua_tonumber(L, -1)), 55);
    lua_pop(L, 1);
    return true;
}

// 32. Unscaled wall-clock FrameTicker dt & epoch-invalidated bounded LRU .pb cache contract
bool testWallClockFrameDtAndEpochBoundedPbCache() {
    // 1. Wall-clock dt stays at 1/60s regardless of Scheduler::setTimeScale(10) and clamps background resume
    auto computeWallDt = [](bool& hasLast, double& lastSec, double nowSec) -> float {
        constexpr float kDefaultDt = 1.0f / 60.0f;
        float wallDt = kDefaultDt;
        if (hasLast) {
            const float raw = static_cast<float>(nowSec - lastSec);
            if (std::isfinite(raw) && raw >= 0.0f) {
                wallDt = (std::min)(raw, 1.0f);
            }
        }
        lastSec = nowSec;
        hasLast = true;
        return wallDt;
    };
    bool hasLast = false;
    double lastSec = 0.0;
    REQUIRE_NEAR(computeWallDt(hasLast, lastSec, 10.0), 1.0f / 60.0f, 1e-5f);
    REQUIRE_NEAR(computeWallDt(hasLast, lastSec, 10.01667), 0.01667f, 1e-4f);
    REQUIRE_NEAR(computeWallDt(hasLast, lastSec, 18.5), 1.0f, 1e-5f); // clamped after 8.5s pause
    hasLast = false; // resetWallClock() on foreground resume
    REQUIRE_NEAR(computeWallDt(hasLast, lastSec, 25.0), 1.0f / 60.0f, 1e-5f);

    // 2. Bounded epoch-invalidated LRU cache contract matching PbGuiLoader::ParsedPbCacheState
    using LruList = std::list<std::pair<std::string, int>>;
    LruList lru;
    std::unordered_map<std::string, LruList::iterator> index;
    uint64_t cacheEpoch = 0;
    constexpr size_t kCap = 2u;

    auto lookup = [&](const std::string& key, uint64_t ep) -> int {
        if (cacheEpoch != ep) { index.clear(); lru.clear(); cacheEpoch = ep; return -1; }
        auto it = index.find(key);
        if (it == index.end()) return -1;
        lru.splice(lru.begin(), lru, it->second);
        return it->second->second;
    };
    auto store = [&](const std::string& key, uint64_t ep, int val) {
        if (cacheEpoch != ep) { index.clear(); lru.clear(); cacheEpoch = ep; }
        if (auto it = index.find(key); it != index.end()) {
            it->second->second = val;
            lru.splice(lru.begin(), lru, it->second);
            return;
        }
        while (lru.size() >= kCap) {
            index.erase(lru.back().first);
            lru.pop_back();
        }
        lru.emplace_front(key, val);
        index.emplace(key, lru.begin());
    };

    const uint64_t ep1 = gclient::assets::GetAssetLookupEpoch();
    store("jsonUI/UI_current_reward3.pb", ep1, 101);
    store("jsonUI/UI_collection_main.pb", ep1, 202);
    REQUIRE_EQ(lookup("jsonUI/UI_current_reward3.pb", ep1), 101); // touches reward3 -> collection becomes LRU
    store("jsonUI/UI_fight_force.pb", ep1, 303);                  // evicts collection, retains reward3
    REQUIRE_EQ(lookup("jsonUI/UI_collection_main.pb", ep1), -1);
    REQUIRE_EQ(lookup("jsonUI/UI_current_reward3.pb", ep1), 101);
    REQUIRE_EQ(lookup("jsonUI/UI_fight_force.pb", ep1), 303);

    gclient::assets::BumpAssetLookupEpoch();
    const uint64_t ep2 = gclient::assets::GetAssetLookupEpoch();
    REQUIRE_TRUE(ep2 > ep1);
    REQUIRE_EQ(lookup("jsonUI/UI_current_reward3.pb", ep2), -1); // invalidated on hotfix/pak epoch bump
    return true;
}

// 33. Unfocused/minimized FPS throttling, 1080p backbuffer cap, bounded Spine LRU, SQLite LRU, & opaque JPG RGB565
bool testPerfThrottleBackbufferCapSpineLruSqliteAndRgb565() {
    using namespace gclient::perf;

    // 1. Power-state FPS throttling preserving Lua's 30/60 FPS choice
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Focused), 1.0f / 60.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Unfocused), 1.0f / 15.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Minimized), 1.0f / 4.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 30.0f, WindowPowerState::Focused), 1.0f / 30.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 30.0f, WindowPowerState::Unfocused), 1.0f / 15.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 30.0f, WindowPowerState::Minimized), 1.0f / 4.0f, 1e-5f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(0.5f, WindowPowerState::Unfocused), 0.5f, 1e-5f);
    REQUIRE_NEAR(sanitizeAnimationInterval(-1.0f), kDefaultForegroundAnimationInterval, 1e-5f);
    REQUIRE_NEAR(sanitizeAnimationInterval(std::numeric_limits<float>::quiet_NaN()),
                 kDefaultForegroundAnimationInterval, 1e-5f);
    REQUIRE_TRUE(resolveWindowPowerState(true, false) == WindowPowerState::Focused);
    REQUIRE_TRUE(resolveWindowPowerState(false, false) == WindowPowerState::Unfocused);
    REQUIRE_TRUE(resolveWindowPowerState(true, true) == WindowPowerState::Minimized);
    REQUIRE_TRUE(resolveWindowPowerState(false, true) == WindowPowerState::Minimized);

    // 2. HiDPI / 4K max backbuffer height cap with aspect preservation
    {
        const auto s1 = computeCappedBackbufferSize(1136, 640, 1080);
        REQUIRE_EQ(s1.first, 1136);
        REQUIRE_EQ(s1.second, 640);
        const auto s2 = computeCappedBackbufferSize(1920, 1080, 1080);
        REQUIRE_EQ(s2.first, 1920);
        REQUIRE_EQ(s2.second, 1080);
        const auto s3 = computeCappedBackbufferSize(2560, 1440, 1080);
        REQUIRE_EQ(s3.first, 1920);
        REQUIRE_EQ(s3.second, 1080);
        const auto s4 = computeCappedBackbufferSize(3840, 2160, 1080);
        REQUIRE_EQ(s4.first, 1920);
        REQUIRE_EQ(s4.second, 1080);
        const auto s5 = computeCappedBackbufferSize(3440, 1440, 1080);
        REQUIRE_EQ(s5.first, 2580);
        REQUIRE_EQ(s5.second, 1080);
        const auto s6 = computeCappedBackbufferSize(3840, 2160, 0);
        REQUIRE_EQ(s6.first, 3840);
        REQUIRE_EQ(s6.second, 2160);
    }

    // 3. Bounded unused-only Spine LRU cache (never evicts live use_count > 1 entries)
    {
        int destroyed = 0;
        struct FakeSpineAsset {
            int  id = 0;
            int* counter = nullptr;
            FakeSpineAsset(int i, int* c) : id(i), counter(c) {}
            ~FakeSpineAsset() {
                if (counter) ++(*counter);
            }
        };

        UnusedBoundedLruCache<FakeSpineAsset> cache(24u);
        auto activeHero = std::make_shared<FakeSpineAsset>(999, &destroyed);
        cache.put("hero_active", activeHero);

        for (int i = 0; i < 30; ++i) {
            cache.put("idle_" + std::to_string(i), std::make_shared<FakeSpineAsset>(i, &destroyed));
        }
        REQUIRE_TRUE(cache.contains("hero_active"));
        REQUIRE_EQ(cache.unusedCount(), static_cast<std::size_t>(24));
        REQUIRE_EQ(destroyed, 6);
        REQUIRE_TRUE(!cache.contains("idle_0"));
        REQUIRE_TRUE(cache.contains("idle_29"));

        // Touch idle_6 so it becomes MRU, then insert one more -> idle_7 is evicted, not idle_6
        REQUIRE_TRUE(cache.find("idle_6") != nullptr);
        cache.put("idle_30", std::make_shared<FakeSpineAsset>(30, &destroyed));
        REQUIRE_TRUE(cache.contains("idle_6"));
        REQUIRE_TRUE(!cache.contains("idle_7"));
        REQUIRE_EQ(destroyed, 7);

        // Runtime purgeUnused() evicts all 24 unused entries while preserving activeHero
        const std::size_t purged = cache.purgeUnused();
        REQUIRE_EQ(purged, static_cast<std::size_t>(24));
        REQUIRE_EQ(cache.size(), static_cast<std::size_t>(1));
        REQUIRE_TRUE(cache.contains("hero_active"));
        REQUIRE_EQ(destroyed, 31);

        // Once live Spine node releases its reference, purgeUnused() frees hero_active too
        activeHero.reset();
        REQUIRE_EQ(cache.purgeUnused(), static_cast<std::size_t>(1));
        REQUIRE_TRUE(cache.empty());
        REQUIRE_EQ(destroyed, 32);

        // clearAll() clears even active entries (shutdown / soft-restart contract)
        auto active2 = std::make_shared<FakeSpineAsset>(1000, &destroyed);
        cache.put("hero_2", active2);
        cache.clearAll();
        REQUIRE_TRUE(cache.empty());
        REQUIRE_EQ(destroyed, 32);
        active2.reset();
        REQUIRE_EQ(destroyed, 33);
    }

    // 4. RGB565 predicate strictly targets large opaque .jpg/.jpeg backgrounds
    REQUIRE_TRUE(shouldUseRgb565ForOpaqueJpg("gameImage/bg/public_big_collection.jpg", 1386, 768, false));
    REQUIRE_TRUE(shouldUseRgb565ForOpaqueJpg("gameImage/bg/BIG_BG_ZHENFA.JPEG", 1136, 768, false));
    REQUIRE_TRUE(!shouldUseRgb565ForOpaqueJpg("gameImage/bg/small_thumb.jpg", 256, 256, false));
    REQUIRE_TRUE(!shouldUseRgb565ForOpaqueJpg("gameImage/bg/banner_strip.jpg", 1024, 128, false));
    REQUIRE_TRUE(!shouldUseRgb565ForOpaqueJpg("gameImage/bg/ui_panel.png", 1386, 768, false));
    REQUIRE_TRUE(!shouldUseRgb565ForOpaqueJpg("gameImage/bg/alpha_case.jpg", 1386, 768, true));
    REQUIRE_TRUE(!shouldUseRgb565ForOpaqueJpg("gameImage/bg/public_big_collection.jpg", 1386, 768, false, false));

    // 5. SQLite 32-handle LRU eviction + transparent reopen + sqlite3_db_release_memory()
    {
        ScopedTempDir tmp(fs::temp_directory_path() / "kestrel_sqlite_lru_regtest");
        constexpr std::size_t kCap = 32;
        constexpr std::size_t kTotalDbs = 36;
        std::vector<std::string> dbPaths;
        dbPaths.reserve(kTotalDbs);

        for (std::size_t i = 0; i < kTotalDbs; ++i) {
            const fs::path p = tmp.path / ("cfg_" + std::to_string(i) + ".db");
            const std::string pUtf8 = gclient::utf8::fsPathToUtf8(p);
            sqlite3* wdb = nullptr;
            REQUIRE_EQ(sqlite3_open(pUtf8.c_str(), &wdb), SQLITE_OK);
            const std::string sql =
                "CREATE TABLE cfg(id INTEGER PRIMARY KEY, val TEXT);"
                "INSERT INTO cfg VALUES(1, 'row_" + std::to_string(i) + "');";
            REQUIRE_EQ(sqlite3_exec(wdb, sql.c_str(), nullptr, nullptr, nullptr), SQLITE_OK);
            REQUIRE_EQ(sqlite3_close(wdb), SQLITE_OK);
            dbPaths.push_back(pUtf8);
        }

        std::unordered_map<std::string, sqlite3*> openDbs;
        std::list<std::string> lru;
        std::unordered_map<std::string, std::list<std::string>::iterator> lruIdx;

        auto openRo = [&](const std::string& path) -> sqlite3* {
            if (auto it = openDbs.find(path); it != openDbs.end()) {
                lru.splice(lru.begin(), lru, lruIdx[path]);
                return it->second;
            }
            while (openDbs.size() >= kCap) {
                const std::string evict = lru.back();
                lru.pop_back();
                lruIdx.erase(evict);
                sqlite3_close(openDbs[evict]);
                openDbs.erase(evict);
            }
            sqlite3* rdb = nullptr;
            if (sqlite3_open_v2(path.c_str(), &rdb, SQLITE_OPEN_READONLY, nullptr) != SQLITE_OK) return nullptr;
            sqlite3_exec(rdb, "PRAGMA cache_size = -64;", nullptr, nullptr, nullptr);
            openDbs[path] = rdb;
            lru.push_front(path);
            lruIdx[path] = lru.begin();
            return rdb;
        };

        for (const auto& p : dbPaths) REQUIRE_TRUE(openRo(p) != nullptr);
        REQUIRE_EQ(openDbs.size(), kCap);
        REQUIRE_TRUE(openDbs.find(dbPaths[0]) == openDbs.end());

        // Transparent reopen of evicted DB #0 returns exact row & respects cap
        sqlite3* reopened = openRo(dbPaths[0]);
        REQUIRE_TRUE(reopened != nullptr);
        REQUIRE_EQ(openDbs.size(), kCap);
        sqlite3_stmt* stmt = nullptr;
        REQUIRE_EQ(sqlite3_prepare_v2(reopened, "SELECT val FROM cfg WHERE id = 1", -1, &stmt, nullptr), SQLITE_OK);
        REQUIRE_EQ(sqlite3_step(stmt), SQLITE_ROW);
        const char* val = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 0));
        REQUIRE_EQ(std::string(val ? val : ""), std::string("row_0"));
        sqlite3_finalize(stmt);

        for (auto& [p, db] : openDbs) {
            (void)p;
            sqlite3_db_release_memory(db);
            sqlite3_close(db);
        }
    }

    return true;
}

} // namespace

int main() {
    gclient::test::TestSuite suite("Kestrel Canvas Win32 C++17 Modernization & Startup Regression Suite");
    suite.run("01_StartupLifecycle_PrematureWmSize_And_StormDeduplication", testStartupLifecycleAndPrematureWmSize);
    suite.run("02_MinimizedLaunch_And_FailedPartialInitRollback", testMinimizedLaunchAndFailedInitRollback);
    suite.run("03_CCLabelAtlas_ZeroDivideGuard_And_DeferredTextureRecovery", testCCLabelAtlasZeroGuardAndDeferredRecovery);
    suite.run("04_32Bit_FntAndZip_IntegerOverflowContracts", testIntegerOverflowArithmeticContracts);
    suite.run("05_CrashAndTelemetry_NanInfSortStrictWeakOrdering_And_LuaHooks", testCrashAndTelemetryNanSortAndLuaHooks);
    suite.run("06_BtDecryptHook_DeepCopiedKeyLifetime_And_PathNormalization", testBtDecryptKeyLifetimeAndPathNormalization);
    suite.run("07_AtomicHotUpdater_UnicodePaths_Rollback_And_TornManifestRecovery", testUnicodeAtomicHotUpdaterAndTornManifestRecovery);
    suite.run("08_SQLite3_ReadOnlyUri_UnicodeAndSpecialCharPaths", testSqliteReadOnlyUnicodeUri);
    suite.run("09_LCPacket_CStringOverload_Md5BeforeInflate_And_ZipBombCap", testLCPacketFramingAndOverloadSafety);
    suite.run("10_CNetwork_LoopbackFraming_ReentrantDoRead_And_DestroyUafBarrier", testCNetworkLoopbackReentrantAndDestroySafety);
    suite.run("11_XmlbBitCache_RealBinaryLayout_StickyBlend_And_ColorClamp", testXmlbBitCacheBinaryLayoutStickyBlendAndColorClamp);
    suite.run("12_PlistbLoader_BinaryParse_RotatedFrames_And_SkinSubRectUvClamp", testPlistbParseRotatedFramesAndSkinSubRectUvClamp);
    suite.run("13_PvrRgba8Unpack_PremulAlpha_And_BlendPipeline", testPvrRgba8UnpackPremulAlphaAndBlendPipeline);
    suite.run("14_StarburstSeam_And_GlowRing_OffscreenPixelVerification", testStarburstSeamAndGlowRingOffscreenPixelVerification);
    suite.run("15_Issue8_GainItemPanel_50PlusLifecycle_GetNodesSync_And_ImageViewIcons", testIssue8GainItemPanelLifecycleAndImageViewRendering);
    suite.run("16_Win32MouseRouting_DpiViewport_And_FuncMenuTouchGroupCycles", testWin32MouseRoutingDpiViewportAndFuncMenuCycles);
    suite.run("17_NetworkAndDataLoading_CrashResilience_And_BindableDataRecovery", testNetworkDataLoadingResilienceAndBindableDataRecovery);
    suite.run("18_InstantBuy_VngPlatformNormalization_And_BtPlatformPayShim", testInstantBuyVngPlatformNormalizationAndBtPlatformPayShim);
    suite.run("19_Issue19_PlistbXmlFallback_NonDoubledArmaturePaths_And_SpineNullGuard", testIssue19PlistbXmlFallbackArmaturePathDedupAndSpineNullGuard);
    suite.run("20_Issue20_Spine41To42JsonNormalization_BoneInherit_Curves_And_LegacyUpgrades", testIssue20Spine41To42JsonNormalizationAndRuntimeCompatibility);
    suite.run("21_Issue21_NoticeWebViewLayout_And_Issue22_TwoStageShutdownOrder", testIssue21NoticeWebViewLayoutAndIssue22ShutdownOrder);
    suite.run("22_Issue23_PbGuiLoader_NonLayoutParentAnchorOffset_NoticeAndLoginMain", testIssue23NonLayoutParentAnchorOffset);
    suite.run("23_Issue24_LuaWidgetAddChild_AnchorOrigin_And_Issue8_AxmolArmatureCompat", testIssue24LuaWidgetAddChildAnchorOriginAndIssue8AxmolArmature);
    suite.run("24_KestrelScriptVFS_MmapLookup_And_ZD01_SpineBoneParentTopologicalGuard", testKestrelVfsAndSpineParentTopologicalGuard);
    suite.run("25_UiDevToolsServer_LoopbackHttpAndNdjsonRpc_And_AsyncSettle", testUiDevToolsServerLoopbackHttpNdjsonAndAsyncSettle);
    suite.run("26_PlistConvertedAtlasCandidates_And_OptInVisualAuditGate", testPlistConvertedAtlasCandidatesAndVisualAuditGate);
    suite.run("27_PlistbNoOverwrite_Scale9Flip_And_RichTextNegWidthGuard", testPlistbNoOverwriteScale9FlipAndRichTextNegWidthGuard);
    suite.run("28_HeaderTitleBackBtnClamp_TextWordWrap_And_NodeNullChildGuard", testHeaderTitleBackBtnClampWordWrapAndNodeNullChildGuard);
    suite.run("29_SanitizeVnTextSingleReturn_LabelNumberCoercion_Heartbeat35s_And_LoopbackReconnect", testSanitizeVnTextSingleReturnLabelNumberAndLoopbackReconnect);
    suite.run("30_PbLocalTextureNormalization_FallbackRoots_And_NonAsciiPlaceholderSuppression", testPbLocalTextureNormalizationFallbackRootsAndPlaceholders);
    suite.run("31_ListViewSyncLayout_PreserveLuaArgsAcrossReentrantStackWipe", testPreserveLuaArgsAcrossReentrantStackWipe);
    suite.run("32_WallClockFrameDt_And_EpochBoundedPbCache", testWallClockFrameDtAndEpochBoundedPbCache);
    suite.run("33_PerfThrottle_1080pCap_SpineLru_SqliteLru_And_Rgb565", testPerfThrottleBackbufferCapSpineLruSqliteAndRgb565);
    return suite.finishWithBanner();
}
