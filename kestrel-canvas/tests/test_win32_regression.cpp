
#include "assets/BtDecryptHook.h"
#include "assets/PlistbLoader.h"
#include "assets/SpineJsonCompat.h"
#include "assets/KestrelScriptVFS.h"
#include "common/KestrelJson.h"
#include "common/KestrelPerfPolicy.h"
#include "common/KestrelUtf8.h"
#include "common/LuaBindTemplates.h"
#include "assets/XmlbArmatureLoader.h"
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

        std::fill(transientKey.begin(), transientKey.end(), static_cast<uint8_t>(0xCCu));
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
    if (!testLayer1CConnectionProtectedLuaCallbacks()) return false;

    ScopedLuaVm vm = makeAmf3LuaVm();
    REQUIRE_TRUE(vm.L != nullptr);
    gclient::bindings::InstallNetworkResilienceHookImpl(vm.L);

    static const char* const kResilienceLua = R"LUA(
        _G.amf3 = require("amf3")
        _G.__LOGS, _G.__MSGBOXES = {}, {}
        _G.CCLuaLog = function(m) _G.__LOGS[#_G.__LOGS + 1] = tostring(m) end
        _G.CCMessageBox = function(m, t) _G.__MSGBOXES[#_G.__MSGBOXES + 1] = { msg = tostring(m), title = tostring(t) } end
        _G.lang = function() return "ERR_PREFIX:" end
        _G.Logger = { showTrace = function() end, showWarning = function() end, showFatal = function() end }
        _G.sendNotification = function() end

        package.preload["lib.Class"] = function()
            local C = { __type = "class" }
            function C:extend_table(n, t) for k, v in pairs(self) do t[k] = v end; t.super, t._NAME = self, n; return t end
            function C:_dealGetterAndSetterMap() self._getterAndSetterMap = {} end
            function C:new(...) local o = setmetatable({ __type = "object" }, { __index = self }); if o.ctor then o:ctor(...) end; return o end
            return C
        end
        package.preload["game.modules.loading.DataLoading"] = function()
            return { new = function() return { visible = false, show = function(s) s.visible = true end, hide = function(s) s.visible = false end } end }
        end
        package.preload["game.modules.loading.ReconnectLoading"] = function()
            return { new = function() return { shown = false, show = function(s) s.shown = true end, hide = function(s) s.shown = false end } end }
        end
        package.preload["game.modules.reconnect.ReconnectProxy"] = function()
            local ins = { startedReasons = {}, isBanSendMsg = function() return false end,
                          start = function(s, d) s.startedReasons[#s.startedReasons + 1] = tostring(d) end, showReconnectPanel = function() end }
            return { _ins = ins, ins = function() return ins end }
        end
        package.preload["game.modules.loading.LoadingManager"] = function()
            local M = require("lib.Class"):extend_table("LoadingManager", {})
            M.NONE_LOADING_TYPE, M.DATA_LOADING_TYPE = 0, 1
            function M:ctor() self._dataLoadingShowCount, self._dataLoadingKeyMap, self._curLoadingType = 0, {}, 0 end
            function M:ins() self._ins = self._ins or self:new(); return self._ins end
            function M:_checkCanShowLoading(t) return self._curLoadingType < t end
            function M:_addLoadingKey(k) self._dataLoadingKeyMap[k] = (self._dataLoadingKeyMap[k] or 0) + 1 end
            function M:_delLoadingKey(k)
                local v = self._dataLoadingKeyMap[k]
                if v then self._dataLoadingKeyMap[k] = (v > 1) and (v - 1) or nil end
            end
            function M:_checkHasLoadingKey() for _, v in pairs(self._dataLoadingKeyMap) do if v and v > 0 then return true end end; return false end
            function M:_forceClearDataLoading()
                self._dataLoadingShowCount, self._dataLoadingKeyMap, self._curLoadingType = 0, {}, 0
                if self._dataLoading then self._dataLoading:hide(); self._dataLoading = nil end
            end
            function M:showDataLoading(k)
                if self._curLoadingType ~= 1 and not self:_checkCanShowLoading(1) then return end
                if k then self:_addLoadingKey(k) else self._dataLoadingShowCount = self._dataLoadingShowCount + 1 end
                if not self._dataLoading then self._dataLoading = require("game.modules.loading.DataLoading"):new(); self._dataLoading:show(); self._curLoadingType = 1 end
            end
            function M:hideDataLoading(k)
                if self._curLoadingType ~= 1 then return end
                if k then self:_delLoadingKey(k) else self._dataLoadingShowCount = self._dataLoadingShowCount - 1 end
                if self._dataLoadingShowCount <= 0 and not self:_checkHasLoadingKey() then self:_forceClearDataLoading() end
            end
            function M:hideSwitchLoading() end
            function M:showReconnectLoading()
                if not self._reconnectLoading and self._curLoadingType == 0 then
                    self._reconnectLoading = require("game.modules.loading.ReconnectLoading"):new(); self._reconnectLoading:show()
                end
            end
            return M
        end
        package.preload["system.Network"] = function()
            local M = require("lib.Class"):extend_table("Network", {})
            M.kETClosedEvent = "Network.onClosed"
            function M:ins() M._ins = M._ins or M:new(); return M._ins end
            function M:ctor() self.mToken, self.mOffset, self.mId, self.mContext, self._timestamp_map, self.log_print = "0", 0, 1, {}, {}, {} end
            function M:onClosed() error("unpatched onClosed") end
            function M:onBodyData() error("unpatched onBodyData") end
            function M:sendMsg() error("unpatched sendMsg") end
            function M:goReconnect(d) g.loadingManager:showReconnectLoading(); require("game.modules.reconnect.ReconnectProxy"):ins():start(d) end
            function M:regPushCallback(m, cb) self.mContext[m] = { cb, {}, true } end
            return M
        end
        package.preload["core.BindableData"] = function()
            local BD = require("lib.Class"):extend_table("BindableData", {})
            BD.network = require("system.Network")
            function BD:toString() return "BindableData" end
            function BD:methodName() return "" end
            function BD:methodArgs() return {} end
            function BD:parseData() end
            function BD:dobindCallback() end
            function BD:initdata(cb)
                self._onReceiveData = cb
                if self._isloading == true then return end
                self.network:ins():sendMsg(self:methodName(), function(ret, args) self:onReceiveData(ret, args) end, self:methodArgs())
                self._isloading = true
            end
            function BD:onReceiveData(ret)
                self:parseData(ret); self._isloading, self.isok = false, true
                if self._onReceiveData then self._onReceiveData(); self._onReceiveData = nil end
            end
            function BD:new(opts)
                local inst = setmetatable({ __type = "object", _bindPropertyMap = {}, _isloading = false, isok = false }, { __index = self })
                inst:_dealGetterAndSetterMap()
                local idx, proxy = {}, {}
                proxy[idx] = inst
                setmetatable(proxy, { __index = function(t, k) return t[idx][k] end, __newindex = function(t, k, v) t[idx][k] = v; t[idx]:dobindCallback(k, v) end })
                if proxy.ctor then proxy:ctor(opts) end
                return proxy
            end
            return BD
        end
        _G.GameUtil = { unzipData = function() return "" end }

        local LM, Net, BD = require("game.modules.loading.LoadingManager"), require("system.Network"), require("core.BindableData")
        _G.g = { loadingManager = LM:ins(), network = Net:ins(), networkUtil = { start = function() end, stop = function() end },
                 mainData = { networkCloseResetDatas = function() end }, noteConst = { NETWORK_CLOSE = "NETWORK_CLOSE" },
                 timeManager = { setOffset = function() end }, host = "127.0.0.1", pid = "p1001" }
        local sentPayloads = {}
        local mockConn = { shouldFailSend = false, close = function() end,
                           send = function(s, d) if s.shouldFailSend then return false end; sentPayloads[#sentPayloads + 1] = d; return true end }
        g.network.mConn = mockConn

        -- 1. Multi-packet batch error isolation + loading cleanup + traceback
        local cb1 = g.network:sendMsg("copy.getReward", function(ret) return ret.reward.itemId end, { copyId = 101 })
        local sub2Ran, sub2Arg = false, nil
        local cb2 = g.network:sendMsg("bag.syncBag", function(ret, args) sub2Ran = (ret and ret.gold == 888); sub2Arg = args and args.tab end, { tab = 2 })
        local batch = amf3.encode({ token = "tok_1", ret = {
            amf3.encode({ err = "ok", callback = { callbackName = cb1 }, ret = { status = 1 } }),
            "\255\000\254corrupt_sub",
            amf3.encode({ err = "ok", callback = { callbackName = cb2 }, ret = { gold = 888 } }),
        }})
        g.network:onBodyData(batch, "\0\0\0\0\0\0\1\0")
        assert(sub2Ran and sub2Arg == 2 and next(g.loadingManager._dataLoadingKeyMap) == nil and g.loadingManager._curLoadingType == 0)
        local sawTb = false
        for _, l in ipairs(_G.__LOGS) do if string.find(l, "stack traceback:", 1, true) then sawTb = true; break end end
        assert(sawTb)

        -- 2. Empty unzipData reconciles orphaned loading keys
        g.loadingManager:showDataLoading("orphan.77")
        g.network:onBodyData("compressed", "\0\0\0\0\0\1\0\0")
        assert(g.loadingManager._dataLoadingKeyMap["orphan.77"] == nil and g.loadingManager._curLoadingType == 0)

        -- 3. Non-ok RPC error with nil host/pid/table token + BindableData reset
        g.host, g.pid, g.network.mToken = nil, nil, { nested = true }
        local ErrBD = BD:extend_table("ErrBD", {}); function ErrBD:methodName() return "arena.enter" end
        local ebd, woken = ErrBD:new(), false
        ebd:initdata(function() woken = true end)
        local eKey = g.network._lastSentCbKey
        g.network:onBodyData(amf3.encode({ err = "some_error", callback = { callbackName = eKey } }), "\0\0\0\0\0\0\0\0")
        assert(g.network.mContext[eKey] == nil and next(g.loadingManager._dataLoadingKeyMap) == nil and not ebd._isloading and not ebd.isok and woken)
        assert(#_G.__MSGBOXES >= 1 and string.find(_G.__MSGBOXES[#_G.__MSGBOXES].msg, "err: some_error", 1, true) ~= nil)

        -- 4. Failed sendMsg & onClosed (preserving showLoginProtect)
        g.network.mToken = "tok_ok"
        mockConn.shouldFailSend = true
        assert(g.network:sendMsg("shop.buy", function() end, { id = 1 }) == nil and next(g.loadingManager._dataLoadingKeyMap) == nil)
        mockConn.shouldFailSend = false
        g.loadingManager:showDataLoading("showLoginProtect")
        local kClose = g.network:sendMsg("user.loginSub", function() end, {})
        g.network:onClosed()
        assert(g.loadingManager._dataLoadingKeyMap[kClose] == nil and g.loadingManager._dataLoadingKeyMap["showLoginProtect"] == 1)
        g.loadingManager:hideDataLoading("showLoginProtect")
        g.network.mContext, g.network.mConn = {}, mockConn

        -- 5. BindableData concurrent waiter coalescing & retry after parseData throw
        local HeroBD = BD:extend_table("HeroBD", {})
        function HeroBD:methodName() return "hero.getAllHeros" end
        HeroBD.shouldThrow = true
        function HeroBD:parseData(d) if self.shouldThrow then local x = nil; return x.y end; self.cnt = d.count end
        local hd, order, sBefore = HeroBD:new(), {}, #sentPayloads
        hd:initdata(function() order[#order + 1] = "W1" end)
        hd:initdata(function() order[#order + 1] = "W2" end)
        assert(#sentPayloads == sBefore + 1)
        g.network:onBodyData(amf3.encode({ err = "ok", callback = { callbackName = g.network._lastSentCbKey }, ret = { count = 5 } }), "\0\0\0\0\0\0\0\0")
        assert(not hd._isloading and not hd.isok and #order == 2 and order[1] == "W1" and order[2] == "W2")
        hd.shouldThrow = false
        hd:initdata(function() order[#order + 1] = "W3" end)
        g.network:onBodyData(amf3.encode({ err = "ok", callback = { callbackName = g.network._lastSentCbKey }, ret = { count = 42 } }), "\0\0\0\0\0\0\0\0")
        assert(not hd._isloading and hd.isok and hd.cnt == 42 and order[3] == "W3")
    )LUA";
    REQUIRE_TRUE(vm.execChecked(kResilienceLua, "LuaCleanHarness FAIL"));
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
    REQUIRE_TRUE(payShim != nullptr && payShim->emitCallback);
    REQUIRE_EQ(payShim->callbackEventId, bt::kPay);
    REQUIRE_EQ(payShim->defaultStatusCode, bt::kHttpSuccess);
    REQUIRE_TRUE(payShim->defaultPayloadJson && std::string(payShim->defaultPayloadJson).find("\"errornu\":\"0\"") != std::string::npos);

    bt::Platform* plat = bt::Platform::getInstance();
    REQUIRE_TRUE(plat != nullptr);
    plat->setAuthProvider(std::make_shared<bt::LocalStubAuthProvider>());

    ScopedLuaVm payVm = makeAmf3LuaVm();
    lua_State* L = payVm.L;
    REQUIRE_TRUE(L != nullptr && tolua_Platform_open(L) == 1);
    lua_pop(L, 1);
    gclient::bindings::InstallNetworkResilienceHookImpl(L);

    REQUIRE_TRUE(payVm.execChecked(R"LUA(
        _G.__MSG_BOX_CALLS, _G.__SDK_EVENTS = 0, {}
        _G.CCMessageBox = function() _G.__MSG_BOX_CALLS = _G.__MSG_BOX_CALLS + 1 end
        Platform:getInstance():initSDK("{}", function(ev, a, b)
            local p = type(b) == "string" and b or tostring(a or "")
            local errNu = string.find(p, '"errornu"%s*:%s*"0"') and "0" or nil
            _G.__SDK_EVENTS[#_G.__SDK_EVENTS + 1] = { ev = ev, errNu = errNu }
            if errNu ~= "0" then _G.CCMessageBox("msg", p) end
        end)
    )LUA", "PartA init FAIL"));
    plat->tickLoop();
    plat->pay("{\"ProductId\":\"1001\"}");
    plat->tickLoop();

    REQUIRE_TRUE(payVm.execChecked(R"LUA(
        assert(_G.__MSG_BOX_CALLS == 0)
        local okPay = false
        for _, it in ipairs(_G.__SDK_EVENTS) do if it.ev == kPay and it.errNu == "0" then okPay = true end end
        assert(okPay)

        _G.__FATAL_LOGS = 0
        _G.Logger = { showFatal = function() _G.__FATAL_LOGS = _G.__FATAL_LOGS + 1 end, showWarning = function() end, showTrace = function() end }
        local mockPl = "android"
        local rows = {
            [1703] = setmetatable({ id = 1703, is_open = 1, recharge_type = 5, consume_money = 5000, Stall = 10, vip_exp = 10, base_reward = {{4, 14374, 1}}, currency_name = "VND", title = "5k", des = "" }, { __index = { m = 1 } }),
            [1959] = { id = 1959, is_open = 1, recharge_type = 5, consume_money = 99000, Stall = 240, vip_exp = 240, base_reward = {{4, 19133, 1}}, currency_name = "VND", title = "TM", des = "" },
        }
        package.preload["utils.SDKUtil"] = function() return { getPL = function() return mockPl end, pay = function() error("unintercepted") end } end
        package.preload["game.dbReader.PayReader"] = function()
            local pr = {}; pr.__index = pr
            function pr:new() return setmetatable({}, pr) end
            function pr:getRowById(id) if id == nil then _G.Logger.showFatal("nil"); error("nil") end; return rows[tonumber(id)] end
            return pr
        end
        local function mkUd()
            local ud = { platform = "android" }; ud.__index = ud
            function ud:new() return setmetatable({ platform = nil }, ud) end
            function ud:parseData(d) self.platform = d and d.platform or nil end
            function ud:onUpdateUser(d) if d and d.platform ~= nil then self.platform = d.platform end end
            return ud
        end
        package.preload["game.gamedata.UserData"], package.preload["game.game_TM.gamedata_TM.UserData"] = mkUd, mkUd

        local sentN, sentTM, popups = {}, {}, {}
        local PR, UD, UDTM, SDK = require("game.dbReader.PayReader"), require("game.gamedata.UserData"), require("game.game_TM.gamedata_TM.UserData"), require("utils.SDKUtil")
        local udInst, udTm = UD:new(), UDTM:new()
        _G.g = {
            isSDK = true, isTM = false, SDKUtil = SDK, databaseManager = { payReader = PR:new() },
            mainData = { userdata = udInst }, mainData_TM = { userdata = udTm },
            panelNameConst = { gainItemListInfoPanel = "gainItemListInfoPanel" },
            panelNameConst_TM = { gainItemListInfoPanel = "tmGainItemListInfoPanel" },
            moduleManager = { open = function(n, r) popups[#popups + 1] = { name = n, reward = r }; return true end },
            network = { sendMsg = function(_, m, cb, a) sentN[#sentN + 1] = { method = m, cb = cb, args = a } end },
            network_TM = { sendMsg = function(_, m, cb, a) sentTM[#sentTM + 1] = { method = m, cb = cb, args = a } end },
        }
        _G.__gclient_apply_net_resilience_sweep()

        for _, v in ipairs({ "android", "", "vnsg2", "vngandroid" }) do mockPl = v; assert(g.SDKUtil.getPL() == "vngandroid") end
        mockPl = "vngios"; assert(g.SDKUtil.getPL() == "vngios")
        udInst:parseData({ platform = "android" }); assert(udInst.platform == "vngandroid")
        udInst:onUpdateUser({ platform = "vngios" }); assert(udInst.platform == "vngios")
        udTm:parseData({ platform = "android" }); assert(udTm.platform == "vngandroid")

        local pr = g.databaseManager.payReader
        assert(pr:getRowById(nil) == nil and pr:getRowById(1603).id == 1703 and pr:getRowById(1859).id == 1959)
        local rMiss = pr:getRowById(9876)
        assert(rMiss.id == 9876 and rMiss.currency_name == "VND" and _G.__FATAL_LOGS == 0)

        g.SDKUtil.pay("1603", "5000", "04", "5k", "VND", "", {4, 2, 1603})
        assert(#sentN == 1 and sentN[1].method == "pay.instantBuy" and sentN[1].args.pay_row.id == 1703 and getmetatable(sentN[1].args.pay_row) == nil)
        sentN[1].cb({ ret = "ok", show_gain_popup = true, reward = {{2, 0, 120}} })
        assert(#popups == 1 and popups[1].name == "gainItemListInfoPanel")

        g.SDKUtil.pay("1859", "99000", "04", "TM", "VND", "", {27, 1, 1859})
        assert(#sentTM == 1 and sentTM[1].method == "tmPay.instantBuy" and sentTM[1].args.pay_row.id == 1959)
        sentTM[1].cb({ ret = "ok", show_gain_popup = true, reward = {{4, 19133, 1}} })
        assert(#popups == 2 and popups[2].name == "tmGainItemListInfoPanel")

        Platform:getInstance():pay('{"ProductId":"1603","ProductPrice":"5000","PayType":"04","ProductName":"P","CurrencyName":"VND","ExtraData":"[4,5,1603]"}')
        assert(#sentN == 2 and sentN[2].args.buy_type == 4 and sentN[2].args.item_id == 5)
    )LUA", "PartBC FAIL"));
    plat->tickLoop();

    // Real CConnection loopback AMF3 pay.instantBuy wire framing verification
    LoopbackTcpListener wireListener;
    REQUIRE_TRUE(wireListener.bindEphemeral(2));
    std::string capturedAmfPayload;
    std::thread wireServer([&]() {
        ScopedSocket client = wireListener.acceptOne();
        if (client.fd != INVALID_SOCKET) {
            char buf[2048] = {};
            const auto n = ::recv(client.fd, buf, sizeof(buf), 0);
            LCPacket::DecodedPacket pkt{};
            if (n >= static_cast<int>(LCPacket::kTotalHeaderSize) &&
                LCPacket::parseLCPacket(buf, static_cast<size_t>(n), pkt)) {
                capturedAmfPayload = pkt.payload;
            }
        }
        wireListener.listenSock.reset();
    });

    CNetwork* net = CNetwork::sharedNetwork();
    CConnection* conn = net->newConnection();
    REQUIRE_TRUE(conn->connect("127.0.0.1", wireListener.port));
    ScopedLuaVm wireVm = makeAmf3LuaVm();
    lua_State* wireL = wireVm.L;
    gclient::bindings::InstallNetworkResilienceHookImpl(wireL);
    lua_pushlightuserdata(wireL, conn);
    lua_pushcclosure(wireL, [](lua_State* s) -> int {
        auto* c = static_cast<CConnection*>(lua_touserdata(s, lua_upvalueindex(1)));
        size_t len = 0; const char* bytes = luaL_checklstring(s, 1, &len);
        lua_pushboolean(s, c->send(std::string(bytes, len), true) ? 1 : 0);
        return 1;
    }, 1);
    lua_setglobal(wireL, "__c_send_packet");
    REQUIRE_EQ(luaL_dostring(wireL, R"LUA(
        local amf3 = require("amf3")
        package.preload["utils.SDKUtil"] = function() return { getPL = function() return "android" end, pay = function() end } end
        package.preload["game.dbReader.PayReader"] = function()
            local M = {}; M.__index = M
            function M:getRowById(id) return tonumber(id) == 1703 and { id = 1703, recharge_type = 5, consume_money = 5000 } or nil end
            return M
        end
        _G.g = { SDKUtil = require("utils.SDKUtil"), databaseManager = { payReader = setmetatable({}, require("game.dbReader.PayReader")) },
                 network = { sendMsg = function(_, m, _, a) assert(__c_send_packet(amf3.encode({ method = m, args = a, token = "t" }))) end } }
        _G.__gclient_apply_net_resilience_sweep()
        g.SDKUtil.pay("1603", "5000", "04", "5k", "VND", "", {4, 2, 1603})
    )LUA"), 0);
    wireServer.join();
    CNetwork::destroySharedNetwork();
    REQUIRE_TRUE(!capturedAmfPayload.empty());
    lua_pushlstring(wireL, capturedAmfPayload.data(), capturedAmfPayload.size());
    lua_setglobal(wireL, "__captured_amf");
    REQUIRE_EQ(luaL_dostring(wireL,
        "local env = require('amf3').decode(__captured_amf); assert(env.method == 'pay.instantBuy' and env.args.pay_id == 1603 and env.args.pay_row.id == 1703)"), 0);
    std::error_code cleanEc;
    fs::remove("device_uuid.txt", cleanEc);
    fs::remove("sdk_cookies.txt", cleanEc);
    return true;
}

bool testIssue19PlistbXmlFallbackArmaturePathDedupAndSpineNullGuard() {
    using gclient::assets::PlistbFileData;
    using gclient::assets::PlistbLoader;

    const std::string xmlFmt2 =
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>frames</key><dict>"
        "<key>shuaxindaiji_01.png</key><dict><key>frame</key><string>{{2,4},{64,68}}</string>"
        "<key>offset</key><string>{-1,2}</string><key>rotated</key><true/>"
        "<key>sourceColorRect</key><string>{{3,2},{64,68}}</string><key>sourceSize</key><string>{72,76}</string></dict>"
        "<key>shuaxindaiji_02.png</key><dict><key>frame</key><string>{{70,4},{48,52}}</string>"
        "<key>offset</key><string>{0,0}</string><key>rotated</key><false/>"
        "<key>sourceSize</key><string>{48,52}</string></dict></dict><key>metadata</key><dict>"
        "<key>format</key><integer>2</integer><key>realTextureFileName</key><string>shuaxindaiji.pvr.ccz</string>"
        "<key>size</key><string>{256,256}</string><key>textureFileName</key><string>shuaxindaiji.pvr.ccz</string>"
        "</dict></dict></plist>";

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

    const std::string xmlFmt3 =
        "\xEF\xBB\xBF<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>frames</key><dict>"
        "<key>fx_glow.png</key><dict><key>aliases</key><array><string>fx_glow_alias.png</string></array>"
        "<key>spriteOffset</key><string>{3,-4}</string><key>spriteSize</key><string>{90,110}</string>"
        "<key>spriteSourceSize</key><string>{100,120}</string><key>textureRect</key><string>{{12,16},{110,90}}</string>"
        "<key>textureRotated</key><true/></dict></dict><key>metadata</key><dict><key>format</key><integer>3</integer>"
        "<key>textureFileName</key><string>fx_sheet.pkm</string></dict></dict></plist>";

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
        R"JSON({"skeleton":{"hash":"L11Hash41","spine":"4.1.00","x":-568,"y":-320,"width":1136,"height":640,"fps":30},"bones":[{"name":"root"},{"name":"fx_glow","parent":"root","transform":"onlyTranslation"},{"name":"fx_ring","parent":"root","transform":"noRotationOrReflection"},{"name":"fx_beam","parent":"fx_glow","transform":"noScaleOrReflection"}],"slots":[{"name":"bg_slot","bone":"root","attachment":"bg_quad"},{"name":"glow_slot","bone":"fx_glow","attachment":"glow_mesh","blend":"additive"}],"skins":[{"name":"default","attachments":{"bg_slot":{"bg_quad":{"x":0,"y":0,"width":1136,"height":640}},"glow_slot":{"glow_mesh":{"type":"mesh","uvs":[0,0,1,0,1,1,0,1],"triangles":[0,1,2,0,2,3],"vertices":[-64,64,64,64,64,-64,-64,-64],"hull":4}}}}],"animations":{"LIHUI":{"slots":{"glow_slot":{"attachment":[{"time":0,"name":"glow_mesh"},{"time":1.0,"name":null}],"rgba":[{"time":0,"color":"ffffffff","curve":[0.25,1.0,0.75,1.0,0.25,1.0,0.75,0.8,0.25,1.0,0.75,0.6,0.25,1.0,0.75,0.0]},{"time":1.0,"color":"ffcc9900"}]}},"bones":{"fx_glow":{"translate":[{"time":0,"x":0,"y":0,"curve":[0.2,0,0.8,120,0.2,0,0.8,-40]},{"time":1.0,"x":120,"y":-40}],"rotate":[{"time":0,"value":0,"curve":"stepped"},{"time":1.0,"value":90}]}}}}})JSON";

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

    const char* legacyJson =
        R"JSON({"skeleton":{"spine":"3.8.99"},"bones":[{"name":"root"},{"name":"orb","parent":"root","inheritRotation":false,"inheritScale":false,"flipX":true}],"slots":[{"name":"s1","bone":"orb","attachment":"m1"}],"skins":{"alt":{"s1":{"m1":{"type":"linkedmesh","parent":"m1","skin":"default","deform":1}}},"default":{"s1":{"m1":{"type":"skinnedmesh","uvs":[0,0,1,0,1,1,0,1],"triangles":[0,1,2,0,2,3],"vertices":[0,0,10,0,10,10,0,10],"hull":4},"orphan_slot":{}}}},"animations":{"idle":{"draworder":[{"time":0}],"ffd":{"default":{"s1":{"m1":[{"time":0,"curve":"linear"},{"time":1.0,"vertices":[1,2]}]}}},"slots":{"s1":{"color":[{"time":0,"color":"ffffffff","curve":[0.25,0.0,0.75,1.0]},{"time":2.0,"color":"ff000000"}]}},"bones":{"orb":{"rotate":[{"time":0,"angle":10,"curve":0.5,"c2":0.25,"c3":0.5,"c4":0.75},{"time":2.0,"angle":110}],"translate":[{"time":0,"x":10,"y":20,"curve":[0.25,0.5,0.75,0.5]},{"time":2.0,"x":50,"y":-20}]}}}}})JSON";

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

    // Verify native C++ get_lua_ref_stats / gc_and_count_refs JSON-RPC reports toluafix_refid_ptr_mapping count & memory KB
    REQUIRE_EQ(luaL_dostring(L,
        "local reg = debug.getregistry()\n"
        "reg['toluafix_refid_ptr_mapping'] = { [1] = {}, [2] = {}, [3] = {} }\n"
        "reg['toluafix_refid_function_mapping'] = { [10] = function() end }\n"), 0);
    REQUIRE_TRUE(sendAllSocket(rpcSock.fd, "{\"id\":5,\"method\":\"get_lua_ref_stats\",\"params\":{}}\n"));
    srv.pollMainThread(L);
    std::memset(rbuf, 0, sizeof(rbuf));
    const auto refN = ::recv(rpcSock.fd, rbuf, sizeof(rbuf) - 1, 0);
    REQUIRE_TRUE(refN > 0);
    const std::string refResp(rbuf, static_cast<std::size_t>(refN));
    REQUIRE_TRUE(refResp.find("\"id\":5") != std::string::npos);
    REQUIRE_TRUE(refResp.find("\"toluafix_refid_ptr_count\":3") != std::string::npos);
    REQUIRE_TRUE(refResp.find("\"toluafix_refid_func_count\":1") != std::string::npos);
    REQUIRE_TRUE(refResp.find("\"lua_memory_kb\":") != std::string::npos);

    // Verify InFlightTracker + step_virtual_frames + wait_quiescent + check_actionable + JSON-RPC 2.0 Batch
    using gclient::diagnostics::UiDevToolsServer;
    auto& tracker = gclient::diagnostics::InFlightTracker::instance();
    tracker.reset();
    UiDevToolsServer::resetVirtualFrameCounter();
    tracker.increment(gclient::diagnostics::InFlightChannel::Http, 1);
    UiDevToolsServer::setVirtualFrameStepper([](lua_State*, int count, float) -> int {
        auto& tr = gclient::diagnostics::InFlightTracker::instance();
        if (tr.count(gclient::diagnostics::InFlightChannel::Http) > 0) {
            tr.decrement(gclient::diagnostics::InFlightChannel::Http, 1);
        }
        return count;
    });

    REQUIRE_EQ(luaL_dostring(L,
        "__GCLIENT_MOCK_ACTIONABLE_WIDGETS__ = {\n"
        "  btn_ok = { match_count = 1, visible = true, enabled = true, receives_events = true, x = 10, y = 20, w = 120, h = 44, drift_per_frame = 0 },\n"
        "  btn_moving = { match_count = 1, visible = true, enabled = true, receives_events = true, x = 10, y = 20, w = 120, h = 44, drift_per_frame = 5 }\n"
        "}\n"), 0);

    const std::string batchReq =
        "[{\"id\":11,\"method\":\"wait_quiescent\",\"params\":{\"max_frames\":10,\"quiet_frames\":2}},"
        "{\"id\":12,\"method\":\"step_virtual_frames\",\"params\":{\"count\":1800,\"dt\":0.0166667}},"
        "{\"id\":13,\"method\":\"check_actionable\",\"params\":{\"name\":\"btn_ok\",\"stable_frames\":2}},"
        "{\"id\":14,\"method\":\"check_actionable\",\"params\":{\"name\":\"btn_moving\",\"stable_frames\":2}}]\n";
    REQUIRE_TRUE(sendAllSocket(rpcSock.fd, batchReq));
    srv.pollMainThread(L);
    std::memset(rbuf, 0, sizeof(rbuf));
    const auto batchN = ::recv(rpcSock.fd, rbuf, sizeof(rbuf) - 1, 0);
    REQUIRE_TRUE(batchN > 0);
    const std::string batchResp(rbuf, static_cast<std::size_t>(batchN));
    REQUIRE_TRUE(!batchResp.empty() && batchResp.front() == '[');
    REQUIRE_TRUE(batchResp.find("\"id\":11") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"quiescent\":true") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"id\":12") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"frames_stepped\":1800") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"id\":13") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"actionable\":true") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"id\":14") != std::string::npos);
    REQUIRE_TRUE(batchResp.find("\"reason\":\"unstable\"") != std::string::npos);
    REQUIRE_TRUE(UiDevToolsServer::totalVirtualFrames() >= 1804u);
    UiDevToolsServer::setVirtualFrameStepper(nullptr);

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

// 29. Wave-4 Critical Fixes: _sanitizeVnText 1-Arg Return, ax.Label/EditBox Strict Arity & Number Coercion,
//     35s Heartbeat/Pong & switchLayer Cleanup, and CConnection 127.0.0.1 Loopback Connect/Reconnect
bool testSanitizeVnTextSingleReturnLabelNumberAndLoopbackReconnect() {
    // Part A: _sanitizeVnText 1-return + strict arity & number coercion on EditBox/Label/Text wrappers
    {
        ScopedLuaVm vm;
        lua_State* L = vm.L;
        REQUIRE_TRUE(L != nullptr);
        REQUIRE_EQ(luaL_dostring(L, R"LUA(
            local function strictStr(f)
                return function(self, ...)
                    assert(select("#", ...) == 1 and type(select(1, ...)) == "string")
                    self[f] = select(1, ...)
                end
            end
            ax = { Label = { create = function() return {} end, createWithSystemFont = function(_, t) return { _str = t } end, setString = strictStr("_str") } }
            axui = {
                Text = { setString = strictStr("_str"), getString = function(s) return s._str end },
                TextBMFont = { setString = strictStr("_str"), getString = function(s) return s._str end },
                TextField = { setString = strictStr("_str"), setText = strictStr("_str"), getString = function(s) return s._str end },
                TextAtlas = { setString = strictStr("_str"), getString = function(s) return s._str end },
                EditBox = { setPlaceHolder = strictStr("_ph"), setText = strictStr("_txt") },
                Button = { setTitleText = strictStr("_title") },
            }
        )LUA"), 0);
        REQUIRE_TRUE(gclient::compat::InstallLua226CompatShim(L));
        REQUIRE_TRUE(vm.evalExpectString(R"LUA(
            local san = rawget(_G, "__gclient_sanitize_vn_text")
            assert(select("#", san("Nhập tên：abc・def")) == 1 and san("Nhập tên：abc・def") == "Nhập tên: abc - def")
            local eb = setmetatable({}, { __index = axui.EditBox })
            eb:setPlaceHolder("Nhập tên bang：tối đa 6 chữ", "extra"); assert(eb._ph == "Nhập tên bang: tối đa 6 chữ")
            eb:setPlaceHolder(nil); assert(eb._ph == ""); eb:setText(98765, "extra"); assert(eb._txt == "98765")
            local lbl = setmetatable({}, { __index = CCLabelTTF })
            lbl:setString(12345); assert(lbl._str == "12345"); lbl:setString(nil); assert(lbl._str == "")
            lbl:setText(54321, "extra"); assert(lbl._str == "54321")
            local uiTxt = setmetatable({}, { __index = Label }); uiTxt:setString(67890); assert(uiTxt._str == "67890")
            local bmf = setmetatable({}, { __index = axui.TextBMFont }); bmf:setString(2468); assert(bmf._str == "2468")
            local ta = setmetatable({}, { __index = axui.TextAtlas }); ta:setStringValue(777); assert(ta._str == "777")
            return "ok"
        )LUA", "ok", "CompatArity"));
    }

    // Part B: Heartbeat pong clears _awaitingPongSince + proxy RPC error clears switchLoading/spinner
    {
        ScopedLuaVm vm = makeAmf3LuaVm();
        lua_State* L = vm.L;
        REQUIRE_EQ(luaL_dostring(L, R"LUA(
            _G._switchHidden, _G._forceCleared = 0, 0
            _G.g = {
                loadingManager = {
                    DATA_LOADING_TYPE = 1, _curLoadingType = 1, _dataLoadingShowCount = 1, _dataLoadingKeyMap = {},
                    showDataLoading = function(s, k) if k then s._dataLoadingKeyMap[k] = 1 else s._dataLoadingShowCount = s._dataLoadingShowCount + 1 end end,
                    hideDataLoading = function(s, k) if k then s._dataLoadingKeyMap[k] = nil else s._dataLoadingShowCount = math.max(0, s._dataLoadingShowCount - 1) end end,
                    _checkHasLoadingKey = function(s) return next(s._dataLoadingKeyMap) ~= nil end,
                    _forceClearDataLoading = function(s) s._dataLoadingShowCount, s._dataLoadingKeyMap = 0, {}; _G._forceCleared = _G._forceCleared + 1 end,
                    hideSwitchLoading = function() _G._switchHidden = _G._switchHidden + 1 end,
                },
                network = { mId = 0, mToken = "tok_1", mContext = {}, mConn = { send = function() return true end }, sendMsg = function() end, onBodyData = function() end },
            }
            package.loaded["core.BaseProxy"] = {
                _finishCheckDataAvailableSafe = function(s) s._finishedSafe = true end,
                _moduleRequest = function() return g.network:sendMsg("statue.getInfo", function() end, {}) end,
                _onModuleDataAvailable = function() end,
            }
        )LUA"), 0);
        gclient::bindings::InstallNetworkResilienceHookImpl(L);
        REQUIRE_TRUE(vm.evalExpectString(R"LUA(
            local amf3, net = require("amf3"), g.network
            net._awaitingPongSince, net._lastRecvTime, net._lastSendTime = os.time() - 9, 100, 100
            local cbKey = net:sendMsg("copy.getList", function() end, {})
            assert(type(cbKey) == "string" and net._lastSendTime > 100)
            net:onBodyData(amf3.encode({ err = "ping" }), "\0\0\0\0\0\0\0\0")
            assert(net._awaitingPongSince == nil and net._lastRecvTime > 100)
            net:onBodyData(amf3.encode({ err = "ok", ret = {}, callback = { callbackName = cbKey } }), "\0\0\0\0\0\0\0\0")
            assert(net._timestamp_last_send == nil)
            local bp = package.loaded["core.BaseProxy"]
            g.loadingManager._curLoadingType, g.loadingManager._dataLoadingShowCount = 1, 1
            local failKey = bp:_moduleRequest()
            net:onBodyData(amf3.encode({ err = "unsupported_method", callback = { callbackName = failKey } }), "\0\0\0\0\0\0\0\0")
            assert(bp._finishedSafe and _G._switchHidden >= 1 and _G._forceCleared >= 1)
            return "ok"
        )LUA", "ok", "Heartbeat35s"));
    }

    // Part C: CConnection 127.0.0.1 loopback connect -> close -> reconnect (same object + fresh connection)
    {
        using gclient::net::CConnection;
        using gclient::net::CNetwork;
        using gclient::net::LCPacket;

        LoopbackTcpListener listener;
        REQUIRE_TRUE(listener.bindEphemeral(8));
        std::atomic<int> accepted{0};
        std::thread srv([&]() {
            for (int r = 0; r < 3; ++r) {
                ScopedSocket cli = listener.acceptOne();
                if (cli.fd == INVALID_SOCKET) break;
                char buf[256] = {};
                const auto n = ::recv(cli.fd, buf, sizeof(buf), 0);
                LCPacket::DecodedPacket pkt{};
                if (n >= static_cast<int>(LCPacket::kTotalHeaderSize) &&
                    LCPacket::parseLCPacket(buf, static_cast<size_t>(n), pkt)) {
                    accepted.fetch_add(1, std::memory_order_acq_rel);
                    const std::string reply = LCPacket::makeLCPacket("ack:" + pkt.payload, false);
                    ::send(cli.fd, reply.data(), static_cast<int>(reply.size()), 0);
                }
            }
            listener.listenSock.reset();
        });

        CNetwork* net = CNetwork::sharedNetwork();
        std::vector<std::string> replies;
        auto attachCb = [&](CConnection* c) {
            c->setHeaderSize(static_cast<int>(LCPacket::kTotalHeaderSize));
            c->setBodyCallback([&replies](const char* b, size_t bl, const char* h, size_t hl) {
                std::string raw(h, hl); raw.append(b, bl);
                LCPacket::DecodedPacket dec{};
                if (LCPacket::parseLCPacket(raw.data(), raw.size(), dec)) replies.push_back(dec.payload);
            });
        };
        auto waitN = [&](size_t n) {
            const auto dl = std::chrono::steady_clock::now() + std::chrono::seconds(3);
            while (replies.size() < n && std::chrono::steady_clock::now() < dl) {
                net->update(0.01f); std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }
        };

        CConnection* c1 = net->newConnection();
        attachCb(c1);
        REQUIRE_TRUE(c1->connect("127.0.0.1", listener.port) && c1->send("round1", true));
        waitN(1);
        c1->close();
        REQUIRE_EQ(c1->getState(), CConnection::State::Closed);
        REQUIRE_TRUE(c1->connect("127.0.0.1", listener.port) && c1->send("round2", true));
        waitN(2);
        c1->close();

        CConnection* c2 = net->newConnection();
        attachCb(c2);
        REQUIRE_TRUE(c2->connect("127.0.0.1", listener.port) && c2->send("round3", true));
        waitN(3);
        c2->close();
        srv.join();
        CNetwork::destroySharedNetwork();

        REQUIRE_EQ(accepted.load(std::memory_order_acquire), 3);
        REQUIRE_EQ(replies.size(), static_cast<size_t>(3));
        REQUIRE_EQ(replies[0], std::string("ack:round1"));
        REQUIRE_EQ(replies[1], std::string("ack:round2"));
        REQUIRE_EQ(replies[2], std::string("ack:round3"));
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

    // 1b. Turbo test mode uncapped 0.0f interval across all power states + TurboWindowPolicy overrides
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Focused, true), 0.0f, 1e-6f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Unfocused, true), 0.0f, 1e-6f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 60.0f, WindowPowerState::Minimized, true), 0.0f, 1e-6f);
    REQUIRE_NEAR(computeEffectiveAnimationInterval(1.0f / 30.0f, WindowPowerState::Minimized, true), 0.0f, 1e-6f);
    {
        const auto defOff = resolveTurboWindowPolicy(false, -1, -1, false);
        REQUIRE_TRUE(!defOff.hiddenWindow && !defOff.noRender && defOff.vsync && !defOff.muteAudio);
        const auto defOn = resolveTurboWindowPolicy(true, -1, -1, false);
        REQUIRE_TRUE(defOn.hiddenWindow && defOn.noRender && !defOn.vsync && defOn.muteAudio);
        const auto showAndRender = resolveTurboWindowPolicy(true, 0, 0, false);
        REQUIRE_TRUE(!showAndRender.hiddenWindow && !showAndRender.noRender && !showAndRender.vsync && showAndRender.muteAudio);
        const auto explicitOnly = resolveTurboWindowPolicy(false, 1, 1, true);
        REQUIRE_TRUE(explicitOnly.hiddenWindow && explicitOnly.noRender && explicitOnly.vsync && explicitOnly.muteAudio);
    }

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
    gclient::test::TestSuite suite("Kestrel Canvas Win32 C++20 Regression & ASan Suite");
    suite.run("01_CrashAndTelemetry_NanInfSortStrictWeakOrdering_And_LuaHooks", testCrashAndTelemetryNanSortAndLuaHooks);
    suite.run("02_BtDecryptHook_DeepCopiedKeyLifetime_And_PathNormalization", testBtDecryptKeyLifetimeAndPathNormalization);
    suite.run("03_AtomicHotUpdater_UnicodePaths_Rollback_And_TornManifestRecovery", testUnicodeAtomicHotUpdaterAndTornManifestRecovery);
    suite.run("04_SQLite3_ReadOnlyUri_UnicodeAndSpecialCharPaths", testSqliteReadOnlyUnicodeUri);
    suite.run("05_LCPacket_CStringOverload_Md5BeforeInflate_And_ZipBombCap", testLCPacketFramingAndOverloadSafety);
    suite.run("06_CNetwork_LoopbackFraming_ReentrantDoRead_And_DestroyUafBarrier", testCNetworkLoopbackReentrantAndDestroySafety);
    suite.run("07_XmlbBitCache_RealBinaryLayout_StickyBlend_And_ColorClamp", testXmlbBitCacheBinaryLayoutStickyBlendAndColorClamp);
    suite.run("08_PlistbLoader_BinaryParse_RotatedFrames_And_SkinSubRectUvClamp", testPlistbParseRotatedFramesAndSkinSubRectUvClamp);
    suite.run("09_NetworkAndDataLoading_CrashResilience_And_BindableDataRecovery", testNetworkDataLoadingResilienceAndBindableDataRecovery);
    suite.run("10_InstantBuy_VngPlatformNormalization_And_BtPlatformPayShim", testInstantBuyVngPlatformNormalizationAndBtPlatformPayShim);
    suite.run("11_Issue19_PlistbXmlFallback_And_ArmaturePathDedup", testIssue19PlistbXmlFallbackArmaturePathDedupAndSpineNullGuard);
    suite.run("12_Issue20_Spine41To42JsonNormalization_BoneInherit_Curves_And_LegacyUpgrades", testIssue20Spine41To42JsonNormalizationAndRuntimeCompatibility);
    suite.run("13_Issue21_NoticeWebViewHtmlParse_And_PlatformBridge", testIssue21NoticeWebViewLayoutAndIssue22ShutdownOrder);
    suite.run("14_KestrelScriptVFS_MmapLookup_And_ZD01_SpineBoneParentTopologicalGuard", testKestrelVfsAndSpineParentTopologicalGuard);
    suite.run("15_UiDevToolsServer_LoopbackHttpAndNdjsonRpc_And_AsyncSettle", testUiDevToolsServerLoopbackHttpNdjsonAndAsyncSettle);
    suite.run("16_PlistConvertedAtlasCandidates_And_OptInVisualAuditGate", testPlistConvertedAtlasCandidatesAndVisualAuditGate);
    suite.run("17_SanitizeVnTextSingleReturn_LabelNumberCoercion_Heartbeat35s_And_LoopbackReconnect", testSanitizeVnTextSingleReturnLabelNumberAndLoopbackReconnect);
    suite.run("18_PbLocalTextureNormalization_FallbackRoots_And_NonAsciiPlaceholderSuppression", testPbLocalTextureNormalizationFallbackRootsAndPlaceholders);
    suite.run("19_ListViewSyncLayout_PreserveLuaArgsAcrossReentrantStackWipe", testPreserveLuaArgsAcrossReentrantStackWipe);
    suite.run("20_WallClockFrameDt_And_EpochBoundedPbCache", testWallClockFrameDtAndEpochBoundedPbCache);
    suite.run("21_PerfThrottle_1080pCap_SpineLru_SqliteLru_And_Rgb565", testPerfThrottleBackbufferCapSpineLruSqliteAndRgb565);
    return suite.finishWithBanner();
}
