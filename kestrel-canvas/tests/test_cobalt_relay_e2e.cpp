// Cross-Project Native C++ Wire E2E Suite (kestrel-canvas <-> cobalt-relay).
// Covers native C++ BT decrypt, LCPacket/AMF3 parity, HTTP MAPI/GTSDK auth,
// real CNetwork TCP framing/S2C pushes, and disconnect/reconnect persistence.
// Gameplay rule invariants live in cobalt-relay invariants_suite.rs & ui_monkey_crawler scenarios.

#include "assets/BtDecryptHook.h"
#include "common/KestrelCrypto.h"
#include "common/KestrelJson.h"
#include "common/KestrelUtf8.h"
#include "net/Amf3WireCodec.h"
#include "net/CConnection.h"
#include "net/CNetwork.h"
#include "net/LCPacket.h"
#include "update/AtomicHotUpdater.h"

#if defined(GCLIENT_WITH_LUAJIT_AMF3)
#include "net/Amf3Module.h"
extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}
#endif

#ifndef _WIN32
#include <arpa/inet.h>
#include <netdb.h>
#include <netinet/in.h>
#include <unistd.h>
#endif

#include "TestHarness.h"

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <initializer_list>
#include <mutex>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <thread>
#include <utility>
#include <vector>

namespace {

using gclient::amf3::Amf3Decoder;
using gclient::amf3::Amf3Encoder;
using gclient::amf3::Amf3Value;
using gclient::json::JsonValue;

constexpr const char* kVnsg2MapiAppKey = "2A0ce68806G8aJ58Mo6_vnsg2@OmZHv";
constexpr const char* kGtsdkGameId     = "GCLIENT";
constexpr const char* kGtsdkAuthSecret = "d345c6c5c29669eae007b682625fbf42";

inline Amf3Value avInt(int64_t v) { return Amf3Value::makeInt(v); }
inline Amf3Value avStr(std::string s) { return Amf3Value::makeString(std::move(s)); }
inline Amf3Value avArr(std::initializer_list<Amf3Value> items) {
    return Amf3Value::makeArray(std::vector<Amf3Value>(items));
}
inline Amf3Value decodeAmf3(std::string_view buf) { return Amf3Decoder(buf).decode(); }

std::string signMapiTarget(const std::string& pathAndQuery, int64_t ts) {
    const auto qPos = pathAndQuery.find('?');
    const std::string path = (qPos == std::string::npos) ? pathAndQuery : pathAndQuery.substr(0, qPos);
    const std::string query = (qPos == std::string::npos) ? std::string() : pathAndQuery.substr(qPos + 1);

    std::vector<std::string> segments;
    std::stringstream ss(query);
    std::string item;
    while (std::getline(ss, item, '&')) {
        if (!item.empty() && item.rfind("sign=", 0) != 0 && item.rfind("time=", 0) != 0) {
            segments.push_back(item);
        }
    }
    segments.push_back("time=" + std::to_string(ts));

    std::vector<std::string> sorted = segments;
    std::sort(sorted.begin(), sorted.end());
    std::string canonical;
    for (const auto& seg : sorted) canonical += seg;
    const std::string sign = gclient::crypto::md5Hex(canonical + kVnsg2MapiAppKey);

    std::string finalQuery;
    for (size_t i = 0; i < segments.size(); ++i) {
        if (i > 0) finalQuery.push_back('&');
        finalQuery += segments[i];
    }
    return path + "?" + finalQuery + "&sign=" + sign;
}

std::string computeGuestAuthSig(const std::string& deviceId, const std::string& ts) {
    return gclient::crypto::md5Hex(std::string(kGtsdkAuthSecret) + kGtsdkGameId + deviceId + ts);
}

std::string computeAccountAuthSig(const std::string& username, const std::string& passMd5, const std::string& ts) {
    return gclient::crypto::md5Hex(std::string(kGtsdkAuthSecret) + kGtsdkGameId + username + passMd5 + ts);
}

struct HttpReply {
    int status = 0;
    std::vector<std::string> cookies;
    JsonValue json;
};

HttpReply httpGetJson(const std::string& host, uint16_t port, const std::string& target,
                      const std::vector<std::string>& cookies = {}) {
    gclient::net::WinsockSession wsa;
    (void)wsa;

    auto sock = gclient::test::connectTcpSocket(host.c_str(), port);
    if (sock.fd == INVALID_SOCKET) throw std::runtime_error("http connect() failed");

    std::ostringstream req;
    req << "GET " << target << " HTTP/1.1\r\nHost: " << host << ":" << port << "\r\nConnection: close\r\n";
    if (!cookies.empty()) {
        req << "Cookie: ";
        for (size_t i = 0; i < cookies.size(); ++i) {
            if (i > 0) req << "; ";
            req << cookies[i];
        }
        req << "\r\n";
    }
    req << "\r\n";
    gclient::test::sendAllSocket(sock.fd, req.str());
    const std::string raw = gclient::test::recvAllSocket(sock.fd);

    const auto split = raw.find("\r\n\r\n");
    if (split == std::string::npos) throw std::runtime_error("invalid HTTP response header");

    HttpReply out;
    std::istringstream hs(raw.substr(0, split));
    std::string statusLine, httpVer, line;
    std::getline(hs, statusLine);
    std::istringstream(statusLine) >> httpVer >> out.status;
    while (std::getline(hs, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        const auto colon = line.find(':');
        if (colon != std::string::npos &&
            gclient::common::equalsAsciiCI(std::string_view(line).substr(0, colon), "set-cookie")) {
            std::string v = line.substr(colon + 1);
            while (!v.empty() && v.front() == ' ') v.erase(v.begin());
            const auto semi = v.find(';');
            out.cookies.push_back(semi == std::string::npos ? v : v.substr(0, semi));
        }
    }
    std::string parseErr;
    if (!gclient::json::parse(raw.substr(split + 4), out.json, &parseErr)) {
        throw std::runtime_error("HTTP JSON parse error: " + parseErr);
    }
    return out;
}

std::string requireJsonStr(const JsonValue& obj, std::string_view key) {
    const JsonValue* v = obj.find(key);
    if (!v) throw std::runtime_error("missing JSON field: " + std::string(key));
    return v->asString();
}

struct AuthTicket {
    std::string pid, qid, uuid, hash;
    uint16_t tcpPort = 0;
};

struct S2cDecodedMsg {
    std::string err, callbackName, token;
    Amf3Value ret;
};

class RealKestrelWireClient {
public:
    RealKestrelWireClient() = default;
    ~RealKestrelWireClient() { disconnect(); }

    bool connectToRelay(const std::string& host, uint16_t port) {
        auto* net = gclient::net::CNetwork::sharedNetwork();
        conn_ = net->newConnection();
        if (!conn_) return false;
        conn_->setHeaderSize(8);
        conn_->setHeadCallback([](const char* hdr, size_t hdrSize) -> uint32_t {
            return (!hdr || hdrSize < 8)
                ? 0
                : gclient::net::LCPacket::readBigEndianU32(reinterpret_cast<const uint8_t*>(hdr));
        });
        conn_->setBodyCallback([this](const char* body, size_t bodyLen, const char* hdr, size_t hdrLen) {
            if (!hdr || hdrLen < 8) return;
            const bool zipped = static_cast<uint8_t>(hdr[5]) != 0;
            const bool multi  = static_cast<uint8_t>(hdr[6]) != 0;
            std::string unpacked;
            if (zipped) {
                if (!gclient::net::LCPacket::zlibDecompress(
                        reinterpret_cast<const uint8_t*>(body), bodyLen, unpacked)) {
                    return;
                }
            } else {
                unpacked.assign(body, bodyLen);
            }
            if (!multi) {
                ingestSingleAmfEnvelope(unpacked);
                return;
            }
            for (size_t off = 0; off + 4 <= unpacked.size();) {
                const uint32_t subLen = gclient::net::LCPacket::readBigEndianU32(
                    reinterpret_cast<const uint8_t*>(unpacked.data() + off));
                off += 4;
                if (off + subLen > unpacked.size()) break;
                ingestSingleAmfEnvelope(unpacked.substr(off, subLen));
                off += subLen;
            }
        });

        if (!conn_->connect(host.c_str(), port)) return false;
        net->addConnection(conn_);
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(5);
        while (std::chrono::steady_clock::now() < deadline) {
            net->update(0.016f);
            if (conn_->isConnected()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        return conn_->isConnected();
    }

    void disconnect() {
        if (conn_) {
            conn_->close();
            gclient::net::CNetwork::sharedNetwork()->removeConnection(conn_);
            conn_ = nullptr;
        }
    }

    S2cDecodedMsg callRpcRawArgs(const std::string& method, Amf3Value rawArgs, bool compressLCPacket = true) {
        ++seq_;
        const bool isTelemetry = (method == "user.stat" || method == "user.guideEvent");
        const std::string cbName = isTelemetry ? method : (method + "_" + std::to_string(seq_));
        Amf3Value reqObj = Amf3Value::makeMap({
            {"method", avStr(method)},
            {"args", std::move(rawArgs)},
            {"token", avStr(token_)},
            {"callback", Amf3Value::makeMap({{"callbackName", avStr(cbName)}})},
        });
        const std::string rawAmf = Amf3Encoder{}.encode(reqObj);
        if (compressLCPacket) {
            if (!conn_->send(rawAmf, true)) throw std::runtime_error("CConnection::send(wrapLCPacket=true) failed");
        } else if (!conn_->send(gclient::net::LCPacket::makeLCPacket(rawAmf, false), false)) {
            throw std::runtime_error("CConnection::send(uncompressed LCPacket) failed");
        }
        return waitInbox(std::chrono::seconds(5),
                         [&](const S2cDecodedMsg& m) { return m.callbackName == cbName; },
                         "S2C callback: " + cbName);
    }

    S2cDecodedMsg callRpc(const std::string& method, std::vector<Amf3Value> args, bool compressLCPacket = true) {
        return callRpcRawArgs(method, Amf3Value::makeArray(std::move(args)), compressLCPacket);
    }

    Amf3Value callOk(const std::string& method, std::vector<Amf3Value> args = {}, bool compressLCPacket = true) {
        auto resp = callRpc(method, std::move(args), compressLCPacket);
        if (resp.err != "ok") throw std::runtime_error(method + " expected err='ok', got err='" + resp.err + "'");
        return std::move(resp.ret);
    }

    std::string callErr(const std::string& method, std::vector<Amf3Value> args = {}, bool compressLCPacket = true) {
        return callRpc(method, std::move(args), compressLCPacket).err;
    }

    void loginTicket(const AuthTicket& tk, std::vector<Amf3Value> extraArgs = {}, bool compressLCPacket = true) {
        std::vector<Amf3Value> args{Amf3Value::makeMap({
            {"AMF", avInt(3)},
            {"pid", avStr(tk.pid)},
            {"qid", avStr(tk.qid.empty() ? tk.pid : tk.qid)},
            {"uuid", avStr(tk.uuid)},
            {"hash", avStr(tk.hash)},
            {"serverID", avStr("game2900161")},
        })};
        for (auto& ex : extraArgs) args.push_back(std::move(ex));
        (void)callOk("user.login", std::move(args), compressLCPacket);
    }

    int64_t connectAndEnterGame(const std::string& host, uint16_t port, const AuthTicket& tk,
                                int64_t createUtid = 0, const std::string& createUname = "") {
        if (!connectToRelay(host, port)) throw std::runtime_error("connectToRelay failed");
        loginTicket(tk);
        if (createUtid > 0 && !createUname.empty()) {
            (void)callOk("user.createUser", {avInt(createUtid), avStr(createUname)});
        }
        const int64_t uid = callOk("user.getUserBeforLogin").get("uid")->asInt();
        if (uid <= 0) throw std::runtime_error("expected positive uid from getUserBeforLogin");
        if (callOk("user.userLogin", {avInt(uid)}).asString() != "ok") {
            throw std::runtime_error("user.userLogin did not return 'ok'");
        }
        return uid;
    }

    S2cDecodedMsg callPing(const std::string& method) {
        Amf3Value reqObj = Amf3Value::makeMap({
            {"method", avStr(method)},
            {"args", Amf3Value::makeEmptyArray()},
            {"token", avStr(token_)},
            {"callback", Amf3Value::makeMap({{"callbackName", avStr(method)}})},
        });
        conn_->send(Amf3Encoder{}.encode(reqObj), true);
        return waitInbox(std::chrono::seconds(3), [](const S2cDecodedMsg& m) { return m.err == "ping"; }, "S2C ping");
    }

    std::vector<S2cDecodedMsg> drainPushes(int waitMs = 100) {
        const auto until = std::chrono::steady_clock::now() + std::chrono::milliseconds(waitMs);
        while (std::chrono::steady_clock::now() < until) {
            gclient::net::CNetwork::sharedNetwork()->update(0.016f);
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        std::lock_guard<std::mutex> lk(mu_);
        std::vector<S2cDecodedMsg> out(inbox_.begin(), inbox_.end());
        inbox_.clear();
        return out;
    }

private:
    template <typename Pred>
    S2cDecodedMsg waitInbox(std::chrono::milliseconds timeout, Pred&& pred, const std::string& waitDesc) {
        const auto deadline = std::chrono::steady_clock::now() + timeout;
        while (std::chrono::steady_clock::now() < deadline) {
            gclient::net::CNetwork::sharedNetwork()->update(0.016f);
            {
                std::lock_guard<std::mutex> lk(mu_);
                for (auto it = inbox_.begin(); it != inbox_.end(); ++it) {
                    if (pred(*it)) {
                        S2cDecodedMsg found = std::move(*it);
                        inbox_.erase(it);
                        return found;
                    }
                }
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(4));
        }
        throw std::runtime_error("Timed out waiting for " + waitDesc);
    }

    void ingestSingleAmfEnvelope(const std::string& amfBytes) {
        Amf3Value env = decodeAmf3(amfBytes);
        S2cDecodedMsg msg;
        if (const auto* e = env.get("err")) msg.err = e->asString();
        if (const auto* cb = env.get("callback")) {
            if (const auto* cbn = cb->get("callbackName")) msg.callbackName = cbn->asString();
        }
        if (const auto* tok = env.get("token")) {
            msg.token = tok->asString();
            if (!msg.token.empty() && msg.token != "0") token_ = msg.token;
        }
        if (const auto* r = env.get("ret")) msg.ret = *r;
        std::lock_guard<std::mutex> lk(mu_);
        inbox_.push_back(std::move(msg));
    }

    gclient::net::CConnection* conn_ = nullptr;
    uint64_t seq_ = 1;
    std::string token_ = "0";
    std::mutex mu_;
    std::deque<S2cDecodedMsg> inbox_;
};

AuthTicket exchangeMapiLoginAndHash(const std::string& httpHost, uint16_t httpPort,
                                    const std::string& userId, const std::string& sessionId,
                                    const std::string& uuidSuffix, int64_t loginTs,
                                    bool checkCookie102) {
    using gclient::utf8::urlEncode;
    auto loginResp = httpGetJson(
        httpHost, httpPort,
        signMapiTarget("/phone/login/?pl=android_vnsg2&gn=vnsg2&os=win32&userid=" + urlEncode(userId) +
                           "&sessionid=" + urlEncode(sessionId),
                       loginTs));
    if (loginResp.cookies.empty() || !loginResp.json.find("pid")) {
        throw std::runtime_error("/phone/login missing cookies or pid");
    }
    const std::string pid = requireJsonStr(loginResp.json, "pid");
    const std::string hashTarget = signMapiTarget(
        "/phone/gethash/?pl=android_vnsg2&gn=vnsg2&pid=" + urlEncode(pid) +
            "&group_id=2900161&uuid=uuid_" + urlEncode(uuidSuffix),
        loginTs + 1);
    if (checkCookie102 && requireJsonStr(httpGetJson(httpHost, httpPort, hashTarget).json, "errornu") != "102") {
        throw std::runtime_error("expected errornu='102' when cookie omitted");
    }
    auto hashResp = httpGetJson(httpHost, httpPort, hashTarget, loginResp.cookies);
    if (requireJsonStr(hashResp.json, "errornu") != "0") throw std::runtime_error("/phone/gethash failed");
    const JsonValue* portNode = hashResp.json.find("port");
    if (!portNode) throw std::runtime_error("/phone/gethash missing port");
    return AuthTicket{pid, userId, "uuid_" + uuidSuffix,
                      requireJsonStr(hashResp.json, "hash"),
                      static_cast<uint16_t>(portNode->asInt64())};
}

AuthTicket strictGuestHandshake(const std::string& httpHost, uint16_t httpPort,
                                const std::string& deviceId, bool checkCookie102) {
    const std::string ts = "1795502000";
    auto guestResp = httpGetJson(
        httpHost, httpPort,
        "/api/login/createUser/guest?deviceID=" + gclient::utf8::urlEncode(deviceId) +
            "&gameID=" + kGtsdkGameId + "&timestamp=" + ts + "&sig=" + computeGuestAuthSig(deviceId, ts));
    if (requireJsonStr(guestResp.json, "errornu") != "0") throw std::runtime_error("guest GTSDK auth failed");
    return exchangeMapiLoginAndHash(httpHost, httpPort, requireJsonStr(guestResp.json, "userID"),
                                    requireJsonStr(guestResp.json, "sessionID"), deviceId, 1795502001, checkCookie102);
}

AuthTicket strictAccountHandshake(const std::string& httpHost, uint16_t httpPort,
                                  const std::string& username, const std::string& password) {
    const std::string ts = "1795502010", pwMd5 = gclient::crypto::md5Hex(password);
    auto acctResp = httpGetJson(
        httpHost, httpPort,
        "/api/login/auth/account?u=" + gclient::utf8::urlEncode(username) + "&p=" + pwMd5 +
            "&gameID=" + kGtsdkGameId + "&timestamp=" + ts + "&sig=" + computeAccountAuthSig(username, pwMd5, ts));
    if (requireJsonStr(acctResp.json, "errornu") != "0") throw std::runtime_error("account GTSDK auth failed");
    return exchangeMapiLoginAndHash(httpHost, httpPort, requireJsonStr(acctResp.json, "userID"),
                                    requireJsonStr(acctResp.json, "sessionID"), username, 1795502011, false);
}

bool hasPush(const std::vector<S2cDecodedMsg>& pushes, const std::string& cbName) {
    return std::any_of(pushes.begin(), pushes.end(),
                       [&](const S2cDecodedMsg& p) { return p.callbackName == cbName; });
}

bool runSelfTests(const std::string& encLuaPath, const std::string& decLuaPath) {
    REQUIRE_TRUE(gclient::assets::HasDecryptKeys());

    if (!encLuaPath.empty() && !decLuaPath.empty()) {
        auto encBuf = gclient::test::readBinaryBytes(encLuaPath);
        const auto decExpected = gclient::test::readBinaryBytes(decLuaPath);
        REQUIRE_EQ(encBuf.size(), static_cast<size_t>(1729));
        REQUIRE_EQ(decExpected.size(), static_cast<size_t>(1697));
        REQUIRE_TRUE(gclient::assets::IsBtEncryptedBuffer(encBuf.data(), encBuf.size()));

        size_t ioSize = encBuf.size();
        gclient::assets::DecryptResult diag;
        REQUIRE_TRUE(gclient::assets::DecryptBuffer(encBuf.data(), &ioSize, "MainTownSceneReader.lua", &diag));
        REQUIRE_EQ(ioSize, decExpected.size());
        REQUIRE_EQ(std::memcmp(encBuf.data(), decExpected.data(), ioSize), 0);
    }

    Amf3Value sample = Amf3Value::makeMap({
        {"method", avStr("user.login")},
        {"args", avArr({avInt(2900161), avStr("TriệuTửLong")})},
        {"token", avStr("0")},
    });
    const std::string pkt = gclient::net::LCPacket::makeLCPacket(Amf3Encoder{}.encode(sample), true);
    REQUIRE_TRUE(gclient::net::LCPacket::isFramedLCPacket(pkt.data(), pkt.size()));
    gclient::net::LCPacket::DecodedPacket decPkt;
    REQUIRE_TRUE(gclient::net::LCPacket::parseLCPacket(pkt.data(), pkt.size(), decPkt, true, true));
    REQUIRE_TRUE(decPkt.md5Valid);
    const Amf3Value round = decodeAmf3(decPkt.payload);
    REQUIRE_EQ(round.get("method")->asString(), std::string("user.login"));
    REQUIRE_EQ(round.get("args")->dense[0].asInt(), 2900161LL);

    // Also verify uncompressed LCPacket round-trip parity
    const std::string rawPkt = gclient::net::LCPacket::makeLCPacket(Amf3Encoder{}.encode(sample), false);
    gclient::net::LCPacket::DecodedPacket decRaw;
    REQUIRE_TRUE(gclient::net::LCPacket::parseLCPacket(rawPkt.data(), rawPkt.size(), decRaw, true, true));
    REQUIRE_TRUE(decRaw.md5Valid);
    REQUIRE_EQ(decodeAmf3(decRaw.payload).get("method")->asString(), std::string("user.login"));

#if defined(GCLIENT_WITH_LUAJIT_AMF3)
    gclient::test::ScopedLuaVm vm([](lua_State* L) { luaopen_amf3_extensions(L); });
    REQUIRE_TRUE(vm.L != nullptr);
    REQUIRE_TRUE(vm.execChecked(
        "local amf3 = require('amf3')\n"
        "local bin = amf3.encode({ method = 'city.enter', args = { 1 }, token = 'tok_1' })\n"
        "local t = amf3.decode(bin)\n"
        "assert(t.method == 'city.enter' and t.args[1] == 1 and t.token == 'tok_1')\n",
        "SelfTest AMF3"));
#endif
    return true;
}

} // namespace

int main(int argc, char** argv) {
    std::string httpHost = "127.0.0.1", tcpHost = "127.0.0.1", encLuaPath, decLuaPath;
    uint16_t httpPort = 0, tcpPort = 0;
    bool selfTestOnly = false, verifyRestart = false;

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--self-test") selfTestOnly = true;
        else if (arg == "--verify-restart") verifyRestart = true;
        else if (arg == "--http-host" && i + 1 < argc) httpHost = argv[++i];
        else if (arg == "--http-port" && i + 1 < argc) httpPort = static_cast<uint16_t>(std::stoi(argv[++i]));
        else if (arg == "--tcp-host" && i + 1 < argc) tcpHost = argv[++i];
        else if (arg == "--tcp-port" && i + 1 < argc) tcpPort = static_cast<uint16_t>(std::stoi(argv[++i]));
        else if (arg == "--enc-lua" && i + 1 < argc) encLuaPath = argv[++i];
        else if (arg == "--dec-lua" && i + 1 < argc) decLuaPath = argv[++i];
    }

    gclient::test::TestSuite suite;
    suite.run("CrossRepo_01_BtDecrypt_LCPacket_And_Amf3_Parity",
              [&]() { return runSelfTests(encLuaPath, decLuaPath); });

    if (selfTestOnly) {
        gclient::net::CNetwork::destroySharedNetwork();
        return suite.finishCompact("self-test mode");
    }
    if (httpPort == 0 || tcpPort == 0) {
        std::fprintf(stderr, "Missing --http-port / --tcp-port for live cobalt-relay mode\n");
        return 2;
    }

    if (verifyRestart) {
        suite.run("CrossRepo_05_VerifyColdRestart_WAL_State", [&]() {
            const auto tk = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", true);
            REQUIRE_EQ(tk.tcpPort, tcpPort);

            const auto lr = httpGetJson(httpHost, httpPort,
                signMapiTarget("/phone/loginrole/?pl=android_vnsg2&gn=vnsg2&pid=" + tk.pid, 1795503000));
            const auto* root = lr.json.find("root");
            REQUIRE_TRUE(root != nullptr && root->find("role") != nullptr);
            const auto& roles = root->find("role")->arrVal;
            REQUIRE_FALSE(roles.empty());
            REQUIRE_EQ(requireJsonStr(roles[0], "uname"), std::string("LongĐởmThần"));

            RealKestrelWireClient client;
            (void)client.connectAndEnterGame(tcpHost, tcpPort, tk);
            REQUIRE_EQ(client.callOk("user.getUser").get("uname")->asString(), std::string("LongĐởmThần"));
            REQUIRE_EQ(client.callOk("user.getVaConfig").get("kestrel_key")->asString(), std::string("win32_ok"));
            client.disconnect();
            return true;
        });

        gclient::net::CNetwork::destroySharedNetwork();
        return suite.finishCompact("restart-verify mode");
    }

    AuthTicket tkA, tkB;
    RealKestrelWireClient clientA, clientB;

    suite.run("CrossRepo_02_StrictHttp_MapiSign_AuthSig_Session102_And_DynamicPort", [&]() {
        auto unsignedVer = httpGetJson(httpHost, httpPort, "/phone/getversion?pl=android_vnsg2&gn=vnsg2");
        REQUIRE_TRUE(unsignedVer.json.find("err_code") != nullptr);
        REQUIRE_EQ(unsignedVer.json.find("err_code")->asInt64(), 403LL);

        for (const char* ep : {
                 "/phone/getversion?pl=android_vnsg2&gn=vnsg2&os=win32",
                 "/phone/serverlist/?pl=android_vnsg2&gn=vnsg2",
                 "/phone/applereview/?pl=android_vnsg2&gn=vnsg2",
                 "/phone/notice/?pl=android_vnsg2&gn=vnsg2",
                 "/phone/supernotice/?pl=android_vnsg2&gn=vnsg2",
             }) {
            auto r = httpGetJson(httpHost, httpPort, signMapiTarget(ep, 1795502000));
            REQUIRE_EQ(r.status, 200);
            REQUIRE_TRUE(r.json.find("err_code") == nullptr || r.json.find("err_code")->asInt64() != 403LL);
        }

        auto unsignedGuest = httpGetJson(
            httpHost, httpPort, "/api/login/createUser/guest?deviceID=kestrel_cpp_alpha&gameID=GCLIENT");
        REQUIRE_EQ(requireJsonStr(unsignedGuest.json, "returnCode"), std::string("-3"));

        auto forgedLogin = httpGetJson(
            httpHost, httpPort,
            signMapiTarget("/phone/login/?pl=android_vnsg2&gn=vnsg2&userid=8888&sessionid=SID_bad", 1795502005));
        REQUIRE_NE(requireJsonStr(forgedLogin.json, "errornu"), std::string("0"));

        tkA = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", true);
        tkB = strictAccountHandshake(httpHost, httpPort, "kestrel_quanvu", "Win32@2026");
        REQUIRE_EQ(tkA.tcpPort, tcpPort);
        REQUIRE_EQ(tkB.tcpPort, tcpPort);
        return true;
    });

    suite.run("CrossRepo_03_RealCNetwork_PreLogin_BadTicket_Ping_And_CoreBootstrap", [&]() {
        REQUIRE_TRUE(clientA.connectToRelay(tcpHost, tcpPort));
        REQUIRE_TRUE(clientB.connectToRelay(tcpHost, tcpPort));

        REQUIRE_EQ(clientA.callErr("user.getUser"), std::string("user_not_logged_in"));
        REQUIRE_EQ(clientA.callErr("user.login",
                                   {Amf3Value::makeMap({{"pid", avStr(tkA.pid)}, {"qid", avStr(tkA.pid)},
                                                        {"hash", avStr("forged_hash_xyz")},
                                                        {"serverID", avStr("game2900161")}})},
                                   false),
                   std::string("invalid_login_hash"));

        REQUIRE_EQ(clientA.callPing("ping").err, std::string("ping"));
        REQUIRE_EQ(clientA.callPing("user.ping").err, std::string("ping"));

        clientA.loginTicket(tkA, {avStr("uuid_kestrel_alpha"), avStr("1.0.1194")}, true);
        (void)clientA.callOk("user.getUserBeforLogin");
        (void)clientA.callOk("user.getRandomName", {avInt(10), avInt(1)});
        (void)clientA.callOk("user.stat", {avInt(1)});

        REQUIRE_EQ(clientA.callErr("user.createUser", {avInt(999), avStr("Bad")}), std::string("invalid_utid"));
        (void)clientA.callOk("user.createUser", {avInt(1), avStr("TriệuTửLong")});

        const int64_t uidA = clientA.callOk("user.getUserBeforLogin").get("uid")->asInt();
        REQUIRE_TRUE(uidA > 0);
        REQUIRE_EQ(clientA.callOk("user.userLogin", {avInt(uidA)}).asString(), std::string("ok"));

        const std::vector<std::pair<std::string, std::vector<Amf3Value>>> bootSteps = {
            {"user.getUser", {}}, {"switchfunc.getSwitch", {}}, {"user.getVaConfig", {}},
            {"formation.get", {}}, {"bag.bagInfo", {Amf3Value::makeEmptyArray()}},
            {"copy.getList", {avInt(1)}}, {"allActivity.getActivityInfo", {}},
            {"mail.getMailBoxList", {}}, {"sign.getInfo", {}}, {"raffle.getInfo", {}},
        };
        for (size_t idx = 0; idx < bootSteps.size(); ++idx) {
            (void)clientA.callOk(bootSteps[idx].first, bootSteps[idx].second, (idx % 2) == 0);
        }
        REQUIRE_EQ(clientA.callErr("nonexistent.fakeMethod"), std::string("unsupported_method"));

        clientB.loginTicket(tkB);
        const auto dupCreate = clientB.callRpc("user.createUser", {avInt(2), avStr("TriệuTửLong")});
        REQUIRE_TRUE(dupCreate.err == "uname_used" || (dupCreate.err == "ok" && dupCreate.ret.asString() == "name_used"));
        (void)clientB.callOk("user.createUser", {avInt(2), avStr("QuanVũVIP")});
        const int64_t uidB = clientB.callOk("user.getUserBeforLogin").get("uid")->asInt();
        REQUIRE_EQ(clientB.callOk("user.userLogin", {avInt(uidB)}).asString(), std::string("ok"));
        return true;
    });

    suite.run("CrossRepo_04_WireSmoke_S2CPush_And_ReconnectResilience", [&]() {
        (void)clientA.drainPushes(20);
        REQUIRE_EQ(clientA.callErr("user.changeUname", {avStr("QuanVũVIP")}), std::string("uname_used"));
        (void)clientA.callOk("user.changeUname", {avStr("LongĐởmThần")});
        (void)clientA.callOk("user.setVaConfig", {avStr("kestrel_key"), avStr("win32_ok")});
        REQUIRE_EQ(clientA.callOk("user.getVaConfig").get("kestrel_key")->asString(), std::string("win32_ok"));
        REQUIRE_TRUE(hasPush(clientA.drainPushes(60), "user.updateUser"));

        // Disconnect and reconnect on a fresh CConnection with a fresh MAPI ticket
        clientA.disconnect();
        const auto tkRe = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", false);
        REQUIRE_EQ(tkRe.tcpPort, tcpPort);
        RealKestrelWireClient reconnected;
        (void)reconnected.connectAndEnterGame(tcpHost, tcpPort, tkRe);
        REQUIRE_EQ(reconnected.callOk("user.getUser").get("uname")->asString(), std::string("LongĐởmThần"));
        REQUIRE_EQ(reconnected.callOk("user.getVaConfig").get("kestrel_key")->asString(), std::string("win32_ok"));
        reconnected.disconnect();
        clientB.disconnect();
        return true;
    });

    gclient::net::CNetwork::destroySharedNetwork();
    return suite.finishCompact("live cobalt-relay mode");
}
