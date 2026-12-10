// Strict Cross-Project End-to-End Integration Test Suite (kestrel-canvas <-> cobalt-relay).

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
#include <cctype>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <initializer_list>
#include <map>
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
inline Amf3Value avBool(bool v) { return Amf3Value::makeBool(v); }
inline Amf3Value avStr(std::string s) { return Amf3Value::makeString(std::move(s)); }
inline Amf3Value avArr(std::initializer_list<Amf3Value> items) {
    return Amf3Value::makeArray(std::vector<Amf3Value>(items));
}
inline Amf3Value decodeAmf3(std::string_view buf) { return Amf3Decoder(buf).decode(); }

Amf3Value decodeZlibAmf3(const std::string& compressed) {
    std::string raw;
    if (!gclient::net::LCPacket::zlibDecompress(
            reinterpret_cast<const uint8_t*>(compressed.data()), compressed.size(), raw)) {
        throw std::runtime_error("LCPacket::zlibDecompress failed on S2C blob");
    }
    return decodeAmf3(raw);
}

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

int64_t sumBagTemplateCount(const Amf3Value& bagRet, const std::string& subBagKey, int64_t targetTid) {
    int64_t total = 0;
    if (const auto* sub = bagRet.get(subBagKey)) {
        for (const auto& [_, item] : sub->fields) {
            const auto* tidVal = item.get("item_template_id");
            const auto* numVal = item.get("item_num");
            if (tidVal && numVal && tidVal->asInt() == targetTid) total += numVal->asInt();
        }
    }
    return total;
}

int64_t findFirstBagGidByTemplate(const Amf3Value& bagRet, const std::string& subBagKey, int64_t targetTid) {
    if (const auto* sub = bagRet.get(subBagKey)) {
        for (const auto& [gidStr, item] : sub->fields) {
            const auto* tidVal = item.get("item_template_id");
            if (tidVal && tidVal->asInt() == targetTid) return std::stoll(gidStr);
        }
    }
    return 0;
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
        suite.run("CrossRepo_16_VerifyColdRestart_WAL_State_CopyProgress_And_ActStar", [&]() {
            const auto tk = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", true);
            REQUIRE_EQ(tk.tcpPort, tcpPort);

            const auto lr = httpGetJson(httpHost, httpPort,
                signMapiTarget("/phone/loginrole/?pl=android_vnsg2&gn=vnsg2&pid=" + tk.pid, 1795503000));
            const auto* root = lr.json.find("root");
            REQUIRE_TRUE(root != nullptr && root->find("role") != nullptr);
            const auto& roles = root->find("role")->arrVal;
            REQUIRE_FALSE(roles.empty());
            REQUIRE_EQ(requireJsonStr(roles[0], "uname"), std::string("LongĐởmThần"));
            REQUIRE_TRUE(roles[0].find("level")->asInt64() >= 35);

            RealKestrelWireClient client;
            (void)client.connectAndEnterGame(tcpHost, tcpPort, tk);

            const auto u = client.callOk("user.getUser");
            REQUIRE_EQ(u.get("uname")->asString(), std::string("LongĐởmThần"));
            REQUIRE_TRUE(u.get("level")->asInt() >= 35LL && u.get("execution")->asInt() > 300LL);
            REQUIRE_EQ(client.callErr("user.buyVipGift", {avInt(1)}), std::string("vip_gift_already_bought"));
            REQUIRE_EQ(client.callOk("user.getVaConfig").get("kestrel_key")->asString(), std::string("win32_ok"));

            const auto cl = client.callOk("copy.getList", {avInt(1)});
            const auto* cd = cl.get("copyData");
            REQUIRE_TRUE(cd != nullptr && cd->get("1001") != nullptr && cd->get("1002") != nullptr);
            const auto* c1001 = cd->get("1001");
            REQUIRE_EQ(c1001->get("star")->asInt(), 15LL);
            REQUIRE_EQ(c1001->get("pass_strongh")->asInt(), 5LL);
            REQUIRE_EQ(c1001->get("prize")->asInt(), 1LL);

            const auto cc = client.callOk("copy.getCopy", {avInt(1001)});
            const auto* vaCopy = cc.get("va_copy");
            REQUIRE_TRUE(vaCopy != nullptr);
            for (const char* stgKey : {"100102", "100105"}) {
                REQUIRE_TRUE(vaCopy->get(stgKey) != nullptr);
                REQUIRE_EQ(vaCopy->get(stgKey)->get("normal_star")->asInt(), 3LL);
                REQUIRE_EQ(vaCopy->get(stgKey)->get("pass")->asInt(), 1LL);
            }
            REQUIRE_EQ(client.callErr("copy.fetchPrize", {avInt(1001), avInt(0)}),
                       std::string("prize_already_claimed"));

            const auto starInfo = client.callOk("activityStarPlayOpen.getInfo");
            for (const char* claimedId : {"1", "4"}) {
                REQUIRE_TRUE(starInfo.get(claimedId) != nullptr &&
                             starInfo.get(claimedId)->kind == Amf3Value::Kind::Bool &&
                             starInfo.get(claimedId)->boolVal);
            }
            REQUIRE_TRUE(starInfo.get("2") == nullptr && starInfo.get("5") == nullptr);
            REQUIRE_EQ(client.callErr("activityStarPlayOpen.receiveGift", {avInt(1)}), std::string("already_claimed"));
            REQUIRE_EQ(client.callErr("activityStarPlayOpen.receiveGift", {avInt(5)}), std::string("level_not_enough"));
            REQUIRE_EQ(client.callErr("activityStarPlayOpen.receiveGift", {avInt(99)}), std::string("invalid_gift_id"));

            const auto bag = client.callOk("bag.bagInfo");
            REQUIRE_TRUE(sumBagTemplateCount(bag, "item", 17002) >= 1LL);
            REQUIRE_EQ(sumBagTemplateCount(bag, "soul", 50406), 35LL);
            REQUIRE_TRUE(sumBagTemplateCount(bag, "item", 10010) >= 20LL);
            REQUIRE_TRUE(sumBagTemplateCount(bag, "item", 22202) >= 3LL);

            client.disconnect();
            return true;
        });

        gclient::net::CNetwork::destroySharedNetwork();
        return suite.finishCompact("restart-verify mode");
    }

    AuthTicket tkA, tkB;
    RealKestrelWireClient clientA, clientB;
    int64_t uidA = 0, uidB = 0, composedHid = 0, craftedArmGid = 0;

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

    suite.run("CrossRepo_03_RealCNetwork_PreLogin_BadTicket_Ping_And_28StepBootstrap", [&]() {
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

        uidA = clientA.callOk("user.getUserBeforLogin").get("uid")->asInt();
        REQUIRE_TRUE(uidA > 0);
        REQUIRE_EQ(clientA.callOk("user.userLogin", {avInt(uidA)}).asString(), std::string("ok"));

        const std::vector<std::pair<std::string, std::vector<Amf3Value>>> bootSteps = {
            {"user.getUser", {}}, {"switchfunc.getSwitch", {}}, {"user.getVaConfig", {}},
            {"formation.get", {}}, {"formation.getPositionInfo", {}},
            {"bag.bagInfo", {Amf3Value::makeEmptyArray()}}, {"copy.getList", {avInt(1)}},
            {"copy.getCopy", {avInt(1001)}}, {"allActivity.getActivityInfo", {}},
            {"activity.getActivityConf", {}}, {"mail.getMailBoxList", {}},
            {"reward.getRewardList", {avInt(0), avInt(0)}}, {"sign.getInfo", {}},
            {"online.getInfo", {}}, {"openOnline.getInfo", {}}, {"raffle.getInfo", {}},
            {"halidom.getInfo", {}}, {"opencarnival.getOpenAchieve", {}},
            {"lordwar.getTempleInfo", {}}, {"crossClanBattle.getTempleInfo", {}},
            {"crossClanBattle.getPromotionInfo", {}}, {"activityAnswer.getInfo", {}},
            {"smallgame.getInfo", {}}, {"user.guideEvent", {avInt(240)}},
            {"barrage.get", {}}, {"barrage.enterRoom", {avInt(1)}},
            {"barrage.getBarrageRecord", {avInt(1)}},
        };
        for (size_t idx = 0; idx < bootSteps.size(); ++idx) {
            (void)clientA.callOk(bootSteps[idx].first, bootSteps[idx].second, (idx % 2) == 0);
        }

        REQUIRE_EQ(clientA.callErr("nonexistent.fakeMethod"), std::string("unsupported_method"));

        clientB.loginTicket(tkB);
        const auto dupCreate = clientB.callRpc("user.createUser", {avInt(2), avStr("TriệuTửLong")});
        REQUIRE_TRUE(dupCreate.err == "uname_used" || (dupCreate.err == "ok" && dupCreate.ret.asString() == "name_used"));
        (void)clientB.callOk("user.createUser", {avInt(2), avStr("QuanVũVIP")});
        uidB = clientB.callOk("user.getUserBeforLogin").get("uid")->asInt();
        REQUIRE_EQ(clientB.callOk("user.userLogin", {avInt(uidB)}).asString(), std::string("ok"));
        return true;
    });

    suite.run("CrossRepo_04_Progression_Rename_Stamina_Copper_HeroBag_VipGift_VaConfig", [&]() {
        (void)clientA.drainPushes(20);
        REQUIRE_EQ(clientA.callErr("user.changeUname", {avStr("QuanVũVIP")}), std::string("uname_used"));
        (void)clientA.callOk("user.changeUname", {avStr("LongĐởmThần")});
        (void)clientA.callOk("user.buyCopper", {avInt(2)});
        (void)clientA.callOk("user.buyExecution", {avInt(1)});
        (void)clientA.callOk("user.addEnergy", {avInt(1)});
        (void)clientA.callOk("user.openHeroBag", {avInt(2)});

        REQUIRE_EQ(clientA.callErr("user.buyVipGift", {avInt(12)}), std::string("vip_too_low"));
        (void)clientA.callOk("user.buyVipGift", {avInt(1)});
        REQUIRE_EQ(clientA.callErr("user.buyVipGift", {avInt(1)}), std::string("vip_gift_already_bought"));
        (void)clientA.callOk("user.getVipGiftInfo");

        (void)clientA.callOk("user.setVaConfig", {avStr("kestrel_key"), avStr("win32_ok")});
        REQUIRE_EQ(clientA.callOk("user.getVaConfig").get("kestrel_key")->asString(), std::string("win32_ok"));
        REQUIRE_TRUE(hasPush(clientA.drainPushes(60), "user.updateUser"));
        return true;
    });

    suite.run("CrossRepo_05_Inventory_42SubBags_UseItem_Sell_Expand_And_Compose", [&]() {
        REQUIRE_EQ(clientA.callOk("bag.openGridByGold", {avInt(5), avStr("arm")}).asString(), std::string("ok"));

        const auto bag = clientA.callOk("bag.bagInfo");
        const int64_t gid22102 = findFirstBagGidByTemplate(bag, "item", 22102);
        const int64_t gid16012 = findFirstBagGidByTemplate(bag, "item", 16012);
        REQUIRE_TRUE(gid22102 > 0 && gid16012 > 0);

        REQUIRE_EQ(clientA.callErr("exchange.useItemInBag", {avInt(39999), avInt(1)}), std::string("item_not_found"));
        REQUIRE_EQ(clientA.callErr("exchange.useItemInBag", {avInt(gid22102), avInt(9999)}),
                   std::string("insufficient_item_count"));

        (void)clientA.drainPushes(20);
        (void)clientA.callOk("exchange.useItemInBag", {avInt(gid22102), avInt(2)});
        (void)clientA.callOk("exchange.useItemInBagByTpl", {avInt(22202), avInt(3)});
        (void)clientA.callOk("bag.sellItems", {avArr({avArr({avInt(gid16012), avInt(0), avInt(5)})})});

        const auto ch = clientA.callOk("exchange.composeHero", {avInt(50101), avInt(1)});
        if (ch.get("hid") != nullptr) composedHid = ch.get("hid")->asInt();

        const auto heroesAfterComp = clientA.callOk("hero.getAllHeroes");
        for (const auto& [k, v] : heroesAfterComp.fields) {
            const int64_t h = std::stoll(k);
            if (h > composedHid && v.get("htid") != nullptr && v.get("htid")->asInt() == 101) composedHid = h;
        }
        if (composedHid == 0) {
            for (const auto& [k, _] : heroesAfterComp.fields) {
                const int64_t h = std::stoll(k);
                if (h > 10000003LL) composedHid = std::max(composedHid, h);
            }
        }
        REQUIRE_TRUE(composedHid > 10000001LL);

        REQUIRE_EQ(clientA.callOk("exchange.composeArm", {avInt(3113001), avInt(1)}).asString(), std::string("ok"));
        craftedArmGid = findFirstBagGidByTemplate(clientA.callOk("bag.bagInfo"), "arm", 113001);
        REQUIRE_TRUE(craftedArmGid >= 10001LL);
        REQUIRE_EQ(clientA.callErr("exchange.composeArm", {avInt(3113001), avInt(1)}),
                   std::string("insufficient_item_count"));

        const auto pushes = clientA.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushes, "bag.update") && hasPush(pushes, "re.hero.new"));
        return true;
    });

    suite.run("CrossRepo_06_HeroRoster_LevelUp_Skill_Surmount_LockGuard_And_Evolve", [&]() {
        REQUIRE_EQ(clientA.callErr("hero.heroLevelUp", {avInt(10000001), avInt(1)}),
                   std::string("protagonist_cannot_level_directly"));

        const auto lv = clientA.callOk("hero.heroLevelUp", {avInt(composedHid), avInt(5)});
        REQUIRE_TRUE(lv.get("newlv") != nullptr);
        REQUIRE_EQ(lv.get("newlv")->asInt(), 6LL);

        (void)clientA.callOk("hero.skillLevelUp", {avInt(composedHid), avInt(2001)});
        (void)clientA.callOk("evolve.surmount", {avInt(composedHid)});
        (void)clientA.callOk("chat.sendWorld", {avInt(1), avStr("/hero 305")});

        int64_t fodderHid = 0;
        for (const auto& [k, v] : clientA.callOk("hero.getAllHeroes").fields) {
            if (v.get("htid")->asInt() == 305) fodderHid = std::stoll(k);
        }
        REQUIRE_TRUE(fodderHid > 0);

        (void)clientA.callOk("hero.lock", {avInt(fodderHid)});
        REQUIRE_EQ(clientA.callErr("evolve.doEvolve", {avInt(composedHid), avArr({avInt(fodderHid)})}),
                   std::string("locked_hero_cannot_sacrifice"));

        (void)clientA.callOk("hero.unLock", {avInt(fodderHid)});
        REQUIRE_EQ(clientA.callErr("evolve.doEvolve", {avInt(composedHid), avArr({avInt(fodderHid)})}),
                   std::string("deployed_hero_cannot_sacrifice"));

        (void)clientA.callOk("formation.unsetHeroFromPosition", {avInt(4)});
        (void)clientA.callOk("evolve.doEvolve", {avInt(composedHid), avArr({avInt(fodderHid)})});
        return true;
    });

    suite.run("CrossRepo_07_Squad_9Grid_LittleFriendPartner_9SlotArming_And_Forge", [&]() {
        REQUIRE_EQ(clientA.callErr("formation.unsetHeroFromPosition", {avInt(1)}),
                   std::string("protagonist_cannot_be_removed"));

        (void)clientA.callOk("chat.sendWorld", {avInt(1), avStr("/level 35")});
        (void)clientA.callOk("formation.setHeroToPosition", {avInt(composedHid), avInt(4)});
        (void)clientA.callOk("formation.transHero", {avInt(2), avInt(4)});

        std::vector<int64_t> active;
        for (const auto& v : clientA.callOk("formation.getHeroes").dense) {
            if (v.asInt() > 0) active.push_back(v.asInt());
        }
        REQUIRE_EQ(active.size(), static_cast<size_t>(4));
        REQUIRE_EQ(clientA.callErr("formation.set", {Amf3Value::makeMap({{"1", avInt(active[0])}})}),
                   std::string("invalid_formation_slot"));

        (void)clientA.callOk("formation.set",
                             {Amf3Value::makeMap({{"3", avInt(active[0])}, {"6", avInt(active[1])},
                                                  {"9", avInt(active[2])}, {"2", avInt(active[3])}})});

        const auto bag = clientA.callOk("bag.bagInfo");
        const int64_t wpnGid = findFirstBagGidByTemplate(bag, "arm", 112001);
        const int64_t trsGid = findFirstBagGidByTemplate(bag, "treasure", 182001);
        REQUIRE_TRUE(wpnGid > 0 && trsGid > 0);

        REQUIRE_EQ(clientA.callErr("formation.addArming", {avInt(1), avInt(1), avInt(trsGid)}),
                   std::string("equip_type_mismatch"));
        (void)clientA.callOk("formation.addArming", {avInt(1), avInt(1), avInt(wpnGid)});
        (void)clientA.callOk("formation.addArming", {avInt(1), avInt(5), avInt(trsGid)});
        (void)clientA.callOk("forge.autoReinforceArm", {avInt(1)});
        (void)clientA.callOk("forge.upgradeArm", {avInt(craftedArmGid), avInt(3)});
        (void)clientA.callOk("formation.transferArming", {avInt(1), avInt(2), avInt(1)});
        (void)clientA.callOk("formation.removeArming", {avInt(1), avInt(5)});

        REQUIRE_EQ(clientB.callOk("formation.getOtherPositionInfo", {avInt(uidA)}).get("uname")->asString(),
                   std::string("LongĐởmThần"));
        return true;
    });

    suite.run("CrossRepo_08_TwoClient_RealTime_Multiplayer_Town_RoyalCity_And_Castle", [&]() {
        (void)clientA.drainPushes(20);
        (void)clientB.drainPushes(20);
        (void)clientA.callOk("city.enter", {avInt(1)});
        (void)clientB.callOk("city.enter", {avInt(1)});
        REQUIRE_TRUE(hasPush(clientA.drainPushes(100), "town.addPlayer"));

        (void)clientB.callOk("town.move", {avInt(600), avInt(210)});
        REQUIRE_TRUE(hasPush(clientA.drainPushes(100), "town.move"));

        (void)clientA.callOk("castle.getInfo");
        (void)clientA.callOk("castle.levelUp");
        (void)clientB.callOk("imperialcity.enter", {avInt(300), avInt(200)});
        (void)clientB.callOk("imperialcity.leave");
        return true;
    });

    suite.run("CrossRepo_09_WorldChat_PersonalWhisper_ZlibHistory_And_GMCommands", [&]() {
        (void)clientB.drainPushes(20);
        (void)clientA.callOk("chat.sendWorld", {avInt(1), avStr("Kestrel C++ <-> Cobalt Rust Live!")});
        (void)clientA.callOk("chat.sendPersonal", {avStr("QuanVũVIP"), avInt(1), avStr("Mật thư từ Kestrel!")});
        REQUIRE_TRUE(hasPush(clientB.drainPushes(100), "re.chat.getMsg"));

        const auto hist = clientB.callOk("chat.getWorldLastMsgs");
        REQUIRE_FALSE(hist.dense.empty());
        REQUIRE_EQ(decodeZlibAmf3(hist.dense[0].strVal).get("message")->get("message")->asString(),
                   std::string("Kestrel C++ <-> Cobalt Rust Live!"));
        return true;
    });

    suite.run("CrossRepo_10_MailBox_RewardCenter_And_GiftCode_Idempotency", [&]() {
        (void)clientA.callOk("mail.sendMail", {avInt(uidB), avStr("Thư Chiến Báo"), avStr("Toàn quân tập kết!")});
        (void)clientB.callOk("mail.getMailBoxList");
        (void)clientB.callOk("mail.readAllMail");

        const auto rl = clientA.callOk("reward.getRewardList", {avInt(0), avInt(50)});
        REQUIRE_FALSE(rl.dense.empty());
        const int64_t rid = rl.dense[0].get("rid")->asInt();
        (void)clientA.callOk("reward.receiveByRidArr", {avArr({avInt(rid)})});
        REQUIRE_NE(clientA.callErr("reward.receiveByRidArr", {avArr({avInt(rid)})}), std::string("ok"));

        (void)clientA.callOk("reward.giftByCode", {avStr("GSERVERVIP888")});
        REQUIRE_NE(clientA.callErr("reward.giftByCode", {avStr("GSERVERVIP888")}), std::string("ok"));
        return true;
    });

    suite.run("CrossRepo_11_TavernRaffle_Gacha_And_Shop_PurchaseRefresh", [&]() {
        (void)clientA.callOk("raffle.buyToken", {avInt(5)});
        (void)clientA.callOk("raffle.singleRaffle", {avInt(2)});
        (void)clientA.callOk("raffle.multiRaffle", {avInt(2)});
        (void)clientA.callOk("raffle.raffleHot");
        (void)clientA.callOk("raffle.refreshHotByHand");

        const std::string gk = clientA.callOk("shop.getInfo", {avInt(1)}).get("goods_key")->asString();
        (void)clientA.callOk("shop.buy", {avInt(1), avStr(gk), avInt(1), avInt(101), avInt(1)});
        (void)clientA.callOk("shop.refresh", {avInt(1)});
        return true;
    });

    suite.run("CrossRepo_12_PvECopy_Attack_Pass_Sweep_And_ZlibBattleRecord", [&]() {
        const int64_t brid = clientA.callOk("copy.attack", {avInt(1001), avInt(100101)}).get("brid")->asInt();
        REQUIRE_EQ(decodeZlibAmf3(clientA.callOk("battle.getRecord", {avInt(brid)}).strVal).get("appraisal")->asInt(), 50LL);
        REQUIRE_EQ(clientA.callErr("battle.getRecord", {avInt(999999)}), std::string("battle_record_not_found"));

        (void)clientA.callOk("copy.pass", {avInt(1001), avInt(100101), Amf3Value::makeEmptyArray()});
        (void)clientA.callOk("copy.sweep", {avInt(1001), avInt(100101), avInt(2)});
        (void)clientA.callOk("copy.fetchFresherReward");
        REQUIRE_EQ(clientA.callErr("copy.fetchFresherReward"), std::string("already_claimed"));
        return true;
    });

    suite.run("CrossRepo_13_PvPArena_RankSwap_DefenderPush_Sign_And_OnlineRewards", [&]() {
        (void)clientB.callOk("arena.enterArena");
        (void)clientA.callOk("arena.enterArena");
        (void)clientB.drainPushes(20);

        const auto ch = clientA.callOk("arena.challenge", {avInt(17), avInt(16), avInt(0), avStr("QuanVũVIP")});
        REQUIRE_EQ(ch.get("position")->asInt(), 16LL);
        REQUIRE_TRUE(hasPush(clientB.drainPushes(100), "re.arena.dataRefresh"));

        (void)clientA.callOk("arena.buyChallengeTimes", {avInt(2)});
        (void)clientA.callOk("arena.fetchChallengeNumReward", {avInt(1)});
        (void)clientA.callOk("sign.signToday");
        REQUIRE_NE(clientA.callErr("sign.signToday"), std::string("ok"));
        (void)clientA.callOk("sign.gainVipSignReward", {avInt(1)});
        (void)clientA.callOk("sign.gainRechargeSignReward", {avInt(1)});
        (void)clientA.callOk("online.fetch", {avInt(1)});
        return true;
    });

    suite.run("CrossRepo_14_FlowA_CopyBattle_SkillIds_Stamina_Rewards_And_ReconnectPersistence", [&]() {
        REQUIRE_EQ(clientA.callErr("copy.attack", {avInt(0), avInt(0)}), std::string("invalid_copy_stage"));
        REQUIRE_EQ(clientA.callErr("copy.attack", {avInt(1001), avInt(200101)}), std::string("invalid_copy_stage"));

        const auto preUser = clientA.callOk("user.getUser");
        const int64_t preExec = preUser.get("execution")->asInt(), preExp = preUser.get("exp")->asInt();
        const int64_t preCopper = preUser.get("copper")->asInt(), preSoul = preUser.get("hero_soul")->asInt();
        const int64_t preGold = preUser.get("gold")->asInt();

        const auto preBag = clientA.callOk("bag.bagInfo");
        const int64_t pre17002 = sumBagTemplateCount(preBag, "item", 17002);
        const int64_t pre16012 = sumBagTemplateCount(preBag, "item", 16012);

        const auto preList = clientA.callOk("copy.getList", {avInt(1)});
        const auto* preChap = preList.get("copyData")->get("1001");
        REQUIRE_TRUE(preChap != nullptr);
        REQUIRE_EQ(preChap->get("star")->asInt(), 3LL);
        REQUIRE_EQ(preChap->get("pass_strongh")->asInt(), 1LL);

        const auto atk = clientA.callOk("copy.attack", {avInt(1001), avInt(100102)});
        REQUIRE_EQ(atk.get("ret")->asString(), std::string("ok"));
        const int64_t brid = atk.get("brid")->asInt();
        REQUIRE_TRUE(brid > 0LL);
        REQUIRE_EQ(atk.get("appraisal")->asInt(), 50LL);

        const auto* drop = atk.get("drop");
        REQUIRE_TRUE(drop != nullptr && drop->get("copper") != nullptr && drop->get("copper")->asInt() > 0LL);
        REQUIRE_TRUE(drop->get("soul") != nullptr && drop->get("soul")->asInt() >= 0LL);
        REQUIRE_TRUE(drop->get("item") != nullptr && !drop->get("item")->fields.empty());

        const auto* bInfo = atk.get("battleInfo");
        REQUIRE_TRUE(bInfo != nullptr);
        REQUIRE_EQ(bInfo->get("isPVP")->asInt(), 0LL);
        const auto* team1 = bInfo->get("arrTeam1")->get("1")->get("arrHero");
        const auto* team2 = bInfo->get("arrTeam2")->get("1")->get("arrHero");
        REQUIRE_TRUE(team1 != nullptr && !team1->fields.empty() && team2 != nullptr && !team2->fields.empty());

        for (const auto* teamHeroMap : {team1, team2}) {
            for (const auto& [_, unit] : teamHeroMap->fields) {
                const auto* skills = unit.get("arrSkill");
                REQUIRE_TRUE(skills != nullptr && skills->dense.size() == 2);
                REQUIRE_EQ(skills->dense[0].dense.size(), static_cast<size_t>(2));
                REQUIRE_EQ(skills->dense[1].dense.size(), static_cast<size_t>(2));
                const int64_t normalSkillId = skills->dense[0].dense[0].asInt();
                const int64_t rageSkillId   = skills->dense[1].dense[0].asInt();
                REQUIRE_TRUE(normalSkillId > 0LL && rageSkillId > 0LL);
                const int64_t unitHtid = unit.get("htid") ? unit.get("htid")->asInt() : 0LL;
                if (teamHeroMap == team1) {
                    REQUIRE_NE(normalSkillId, 1201LL);
                    if (unitHtid == 1LL || unitHtid == 101LL || unitHtid == 401LL ||
                        unitHtid == 406LL || unitHtid == 426LL) {
                        const int64_t base = unitHtid * 100LL;
                        REQUIRE_TRUE((normalSkillId == base + 2LL && rageSkillId == base + 1LL) ||
                                     (normalSkillId == 1001LL && rageSkillId == 2001LL));
                    }
                } else {
                    REQUIRE_TRUE(unitHtid > 20000LL || normalSkillId > 0LL);
                }
            }
        }

        const auto* arrSeed = atk.get("arrSeed");
        const auto* uInfo = atk.get("userInfo");
        REQUIRE_TRUE(arrSeed != nullptr && !arrSeed->dense.empty());
        REQUIRE_TRUE(uInfo != nullptr && uInfo->get("1") != nullptr && uInfo->get("2") != nullptr);
        REQUIRE_EQ(uInfo->get("1")->get("uid")->asInt(), uidA);

        const auto* fightRetBlob = atk.get("fightRet");
        REQUIRE_TRUE(fightRetBlob != nullptr && !fightRetBlob->strVal.empty());
        const Amf3Value fightReport = decodeZlibAmf3(fightRetBlob->strVal);
        REQUIRE_EQ(fightReport.get("brid")->asInt(), brid);
        REQUIRE_EQ(fightReport.get("appraisal")->asInt(), 50LL);
        REQUIRE_TRUE(fightReport.get("round")->asInt() >= 1LL);
        REQUIRE_TRUE(fightReport.get("heroResoultInfo") != nullptr && fightReport.get("statisticalDataInfo") != nullptr);
        if (const auto* rq = fightReport.get("rageQueue")) {
            for (const auto& step : rq->dense) {
                const int64_t rqSid = step.get("skillId")->asInt();
                REQUIRE_TRUE(rqSid > 0LL && rqSid != 1201LL);
            }
        }

        REQUIRE_EQ(decodeZlibAmf3(clientA.callOk("battle.getRecord", {avInt(brid)}).strVal).get("appraisal")->asInt(), 50LL);

        (void)clientA.drainPushes(20);
        const auto pass = clientA.callOk("copy.pass", {avInt(1001), avInt(100102), Amf3Value::makeEmptyArray()});
        REQUIRE_EQ(pass.get("ret")->asString(), std::string("ok"));
        REQUIRE_EQ(pass.get("battle_result")->asInt(), 1LL);
        REQUIRE_EQ(pass.get("brid")->asInt(), brid);
        REQUIRE_EQ(pass.get("star")->asInt(), 3LL);
        REQUIRE_EQ(pass.get("exp")->asInt(), 2100LL);
        const int64_t dropCopper = pass.get("drop")->get("copper")->asInt();
        const int64_t dropSoul   = pass.get("drop")->get("soul")->asInt();
        REQUIRE_TRUE(dropCopper > 0LL && dropSoul >= 0LL);
        REQUIRE_TRUE(pass.get("drop")->get("item") != nullptr && !pass.get("drop")->get("item")->fields.empty());

        const auto passPushes = clientA.drainPushes(60);
        REQUIRE_TRUE(hasPush(passPushes, "user.updateUser") && hasPush(passPushes, "bag.update"));

        const auto midUser = clientA.callOk("user.getUser");
        REQUIRE_TRUE(midUser.get("execution")->asInt() <= preExec - 5 ||
                     midUser.get("level")->asInt() > preUser.get("level")->asInt());
        REQUIRE_TRUE(midUser.get("level")->asInt() > preUser.get("level")->asInt() ||
                     midUser.get("exp")->asInt() == preExp + 2100);
        REQUIRE_EQ(midUser.get("copper")->asInt(), preCopper + dropCopper);
        REQUIRE_EQ(midUser.get("hero_soul")->asInt(), preSoul + dropSoul);
        REQUIRE_TRUE(sumBagTemplateCount(clientA.callOk("bag.bagInfo"), "item", 17002) >= pre17002);

        for (int64_t stg : {100103LL, 100105LL, 100106LL}) {
            REQUIRE_EQ(clientA.callOk("copy.attack", {avInt(1001), avInt(stg)}).get("appraisal")->asInt(), 50LL);
            REQUIRE_EQ(clientA.callOk("copy.pass", {avInt(1001), avInt(stg), Amf3Value::makeEmptyArray()}).get("star")->asInt(), 3LL);
        }

        REQUIRE_EQ(clientA.callOk("copy.fetchPrize", {avInt(1001), avInt(0)}).get("prize")->asInt(), 1LL);
        REQUIRE_EQ(clientA.callErr("copy.fetchPrize", {avInt(1001), avInt(0)}), std::string("prize_already_claimed"));

        const auto tkReconn = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", false);
        RealKestrelWireClient reconnA;
        (void)reconnA.connectAndEnterGame(tcpHost, tcpPort, tkReconn);

        const auto recUser = reconnA.callOk("user.getUser");
        REQUIRE_TRUE(recUser.get("execution")->asInt() <= preExec - 20 ||
                     recUser.get("level")->asInt() > preUser.get("level")->asInt());
        REQUIRE_TRUE(recUser.get("level")->asInt() >= preUser.get("level")->asInt());
        REQUIRE_TRUE(recUser.get("copper")->asInt() > preCopper && recUser.get("hero_soul")->asInt() >= preSoul);
        REQUIRE_TRUE(recUser.get("gold")->asInt() > preGold);

        const auto recBag = reconnA.callOk("bag.bagInfo");
        REQUIRE_TRUE(sumBagTemplateCount(recBag, "item", 17002) >= pre17002 &&
                     sumBagTemplateCount(recBag, "item", 16012) >= pre16012);

        const auto recList = reconnA.callOk("copy.getList", {avInt(1)});
        const auto* recC1001 = recList.get("copyData")->get("1001");
        REQUIRE_TRUE(recC1001 != nullptr && recList.get("copyData")->get("1002") != nullptr);
        REQUIRE_EQ(recC1001->get("star")->asInt(), 15LL);
        REQUIRE_EQ(recC1001->get("pass_strongh")->asInt(), 5LL);
        REQUIRE_EQ(recC1001->get("prize")->asInt(), 1LL);

        const auto recCopy = reconnA.callOk("copy.getCopy", {avInt(1001)});
        REQUIRE_EQ(recCopy.get("va_copy")->get("100102")->get("normal_star")->asInt(), 3LL);
        REQUIRE_EQ(recCopy.get("va_copy")->get("100105")->get("normal_star")->asInt(), 3LL);

        reconnA.disconnect();
        return true;
    });

    suite.run("CrossRepo_15_FlowB_ActStar_ReceiveGift_Eligibility_Bag_Dup_And_Persistence", [&]() {
        const auto initInfo = clientA.callOk("activityStarPlayOpen.getInfo");
        REQUIRE_TRUE(initInfo.dense.empty() && initInfo.fields.empty());

        for (int64_t badId : {0LL, -1LL, 99LL}) {
            REQUIRE_EQ(clientA.callErr("activityStarPlayOpen.receiveGift", {avInt(badId)}), std::string("invalid_gift_id"));
        }
        REQUIRE_EQ(clientB.callErr("activityStarPlayOpen.receiveGift", {avInt(3)}), std::string("level_not_enough"));
        for (int64_t highId : {5LL, 7LL}) {
            REQUIRE_EQ(clientA.callErr("activityStarPlayOpen.receiveGift", {avInt(highId)}), std::string("level_not_enough"));
        }

        const auto preUser = clientA.callOk("user.getUser");
        const int64_t preGold = preUser.get("gold")->asInt(), preCopper = preUser.get("copper")->asInt();
        const auto preBag = clientA.callOk("bag.bagInfo");
        const int64_t pre10010 = sumBagTemplateCount(preBag, "item", 10010);
        const int64_t pre22202 = sumBagTemplateCount(preBag, "item", 22202);
        const int64_t pre50406 = sumBagTemplateCount(preBag, "soul", 50406);

        (void)clientA.drainPushes(20);
        const auto claim1 = clientA.callOk("activityStarPlayOpen.receiveGift", {avInt(1)});
        REQUIRE_EQ(claim1.get("ret")->asString(), std::string("ok"));
        REQUIRE_EQ(claim1.get("id")->asInt(), 1LL);

        const auto* rw1 = claim1.get("reward");
        REQUIRE_TRUE(rw1 != nullptr && rw1->dense.size() == 4);
        REQUIRE_EQ(rw1->dense[0].dense[0].asInt(), 2LL);
        REQUIRE_EQ(rw1->dense[0].dense[2].asInt(), 188LL);
        REQUIRE_EQ(rw1->dense[1].dense[0].asInt(), 1LL);
        REQUIRE_EQ(rw1->dense[1].dense[2].asInt(), 50000LL);
        REQUIRE_EQ(rw1->dense[2].dense[0].asInt(), 4LL);
        REQUIRE_EQ(rw1->dense[2].dense[1].asInt(), 10010LL);
        REQUIRE_EQ(rw1->dense[2].dense[2].asInt(), 20LL);
        REQUIRE_EQ(rw1->dense[3].dense[0].asInt(), 4LL);
        REQUIRE_EQ(rw1->dense[3].dense[1].asInt(), 50406LL);
        REQUIRE_EQ(rw1->dense[3].dense[2].asInt(), 10LL);

        const auto pushes1 = clientA.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushes1, "user.updateUser") && hasPush(pushes1, "bag.update"));

        const auto claim4 = clientA.callOk("activityStarPlayOpen.receiveGift", {avInt(4)});
        REQUIRE_EQ(claim4.get("id")->asInt(), 4LL);
        const auto* rw4 = claim4.get("reward");
        REQUIRE_TRUE(rw4 != nullptr && rw4->dense.size() == 4);
        REQUIRE_EQ(rw4->dense[2].dense[1].asInt(), 22202LL);
        REQUIRE_EQ(rw4->dense[2].dense[2].asInt(), 3LL);
        REQUIRE_EQ(rw4->dense[3].dense[1].asInt(), 50406LL);
        REQUIRE_EQ(rw4->dense[3].dense[2].asInt(), 25LL);

        const auto postUser = clientA.callOk("user.getUser");
        REQUIRE_EQ(postUser.get("gold")->asInt(), preGold + 188 + 588);
        REQUIRE_EQ(postUser.get("copper")->asInt(), preCopper + 50000 + 200000);

        const auto postBag = clientA.callOk("bag.bagInfo");
        REQUIRE_EQ(sumBagTemplateCount(postBag, "item", 10010), pre10010 + 20);
        REQUIRE_EQ(sumBagTemplateCount(postBag, "item", 22202), pre22202 + 3);
        REQUIRE_EQ(sumBagTemplateCount(postBag, "soul", 50406), pre50406 + 35);

        for (int64_t dupId : {1LL, 4LL}) {
            REQUIRE_EQ(clientA.callErr("activityStarPlayOpen.receiveGift", {avInt(dupId)}), std::string("already_claimed"));
        }
        REQUIRE_EQ(clientA.callOk("user.getUser").get("gold")->asInt(), preGold + 188 + 588);

        const auto postInfo = clientA.callOk("activityStarPlayOpen.getInfo");
        REQUIRE_TRUE(postInfo.get("1") != nullptr && postInfo.get("1")->boolVal);
        REQUIRE_TRUE(postInfo.get("4") != nullptr && postInfo.get("4")->boolVal && postInfo.get("2") == nullptr);

        const auto tkReconn = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_alpha", false);
        RealKestrelWireClient reconnStar;
        (void)reconnStar.connectAndEnterGame(tcpHost, tcpPort, tkReconn);

        const auto recInfo = reconnStar.callOk("activityStarPlayOpen.getInfo");
        REQUIRE_TRUE(recInfo.get("1") != nullptr && recInfo.get("1")->boolVal &&
                     recInfo.get("4") != nullptr && recInfo.get("4")->boolVal);
        REQUIRE_EQ(reconnStar.callErr("activityStarPlayOpen.receiveGift", {avInt(1)}), std::string("already_claimed"));
        REQUIRE_EQ(sumBagTemplateCount(reconnStar.callOk("bag.bagInfo"), "soul", 50406), pre50406 + 35);

        reconnStar.disconnect();
        return true;
    });

    suite.run("CrossRepo_17_AllModes_TavernRaffle_Shops_BagSell_TMNamespace_And_Dungeons", [&]() {
        const auto tkC = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_modes_c", true);
        RealKestrelWireClient clientC;
        (void)clientC.connectAndEnterGame(tcpHost, tcpPort, tkC, 1, "ChiêuMộQA");
        (void)clientC.callOk("chat.sendWorld", {avInt(1), avStr("/level 60")});
        (void)clientC.callOk("chat.sendWorld", {avInt(1), avStr("/gold 50000")});
        (void)clientC.drainPushes(30);

        const auto rInfo = clientC.callOk("raffle.getInfo");
        REQUIRE_TRUE(rInfo.get("raffle") != nullptr && rInfo.get("hot_raffle") != nullptr && rInfo.get("red_raffle") != nullptr);

        const auto rOne = clientC.callOk("raffle.singleRaffle", {avInt(1)});
        REQUIRE_TRUE(rOne.get("reward") != nullptr && rOne.get("reward")->dense.size() == 1);
        REQUIRE_FALSE(rOne.get("reward")->dense[0].fields.empty());

        const auto rTen = clientC.callOk("raffle.multiRaffle", {avInt(2)});
        REQUIRE_TRUE(rTen.get("reward") != nullptr && rTen.get("reward")->dense.size() == 10 &&
                     rTen.get("senior_luck_num") != nullptr);

        REQUIRE_FALSE(clientC.callOk("rebel.getRebelInfo").fields.empty());
        (void)clientC.callOk("tmShop.getInfo", {avInt(8)});
        (void)clientC.callOk("tmShop.buy", {avInt(8), avStr("0"), avInt(1), avInt(1), avInt(1)});
        REQUIRE_TRUE(clientC.callOk("tmShop.refresh", {avInt(12)}).get("goods_key") != nullptr);
        REQUIRE_FALSE(clientC.callOk("tmUser.buyCopper", {avInt(2)}).dense.empty());
        REQUIRE_EQ(clientC.callOk("tmUser.buyVipGift", {avInt(0)}).asString(), std::string("ok"));

        (void)clientC.callOk("chat.sendWorld", {avInt(1), avStr("/item 50406 10")});
        const int64_t soulGid = findFirstBagGidByTemplate(clientC.callOk("tmBag.bagInfo"), "soul", 50406);
        REQUIRE_TRUE(soulGid >= 50001LL && soulGid <= 60000LL);
        (void)clientC.callOk("tmRefinery.refinerySoul", {avArr({avInt(soulGid)})});

        (void)clientC.callOk("babeltower.getBabeltowerInfo");
        (void)clientC.callOk("copy_daily.getInfo", {avInt(1)});
        (void)clientC.callOk("dota.attack", {avInt(1)});
        (void)clientC.callOk("dota.pass", {avInt(1), avBool(true)});
        (void)clientC.callOk("eatChicken.eat");

        clientC.disconnect();
        return true;
    });

    suite.run("CrossRepo_18_ActiveEventsAndOneClickInstantBuy", [&]() {
        const auto tkD = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_instant_buy_d", true);
        RealKestrelWireClient clientD;
        (void)clientD.connectAndEnterGame(tcpHost, tcpPort, tkD, 1, "VạnSựNhưÝ");
        (void)clientD.callOk("chat.sendWorld", {avInt(1), avStr("/level 60")});
        (void)clientD.drainPushes(30);

        const auto actConf = clientD.callOk("activity.getActivityConf");
        REQUIRE_TRUE(!actConf.fields.empty() || !actConf.dense.empty());
        REQUIRE_TRUE(clientD.callOk("dailyDiscount.getInfo").get("productBuy") != nullptr);

        const int64_t gold0    = clientD.callOk("user.getUser").get("gold")->asInt();
        const int64_t pre22102 = sumBagTemplateCount(clientD.callOk("bag.bagInfo"), "item", 22102);

        const auto ddFree = clientD.callOk("dailyDiscount.receive", {avInt(1)});
        REQUIRE_TRUE(ddFree.asString() == "ok" || (ddFree.get("ret") != nullptr && ddFree.get("ret")->asString() == "ok"));
        REQUIRE_TRUE(clientD.callOk("user.getUser").get("gold")->asInt() >= gold0 + 20);
        const auto bagAfterFree = clientD.callOk("bag.bagInfo");
        REQUIRE_TRUE(sumBagTemplateCount(bagAfterFree, "item", 22102) >= pre22102 + 1);

        auto sendInstantBuy = [&](int64_t payId, int64_t payPrice, const std::string& payType,
                                  const std::string& productName, int64_t buyType, int64_t itemId,
                                  Amf3Value payRow = Amf3Value::makeNull()) {
            std::map<std::string, Amf3Value> m{
                {"pay_id", avInt(payId)}, {"pay_id_str", avStr(std::to_string(payId))},
                {"pay_price", avInt(payPrice)}, {"pay_type", avStr(payType)},
                {"product_name", avStr(productName)}, {"buy_type", avInt(buyType)}, {"item_id", avInt(itemId)},
            };
            if (buyType > 0 || itemId > 0) m["extra_data"] = avArr({avInt(buyType), avInt(itemId), avInt(payId)});
            if (payRow.kind == Amf3Value::Kind::Map) m["pay_row"] = std::move(payRow);
            Amf3Value mapVal;
            mapVal.kind = Amf3Value::Kind::Map;
            mapVal.fields = std::move(m);
            return clientD.callRpcRawArgs("pay.instantBuy", std::move(mapVal));
        };

        (void)clientD.drainPushes(20);
        const int64_t pre14374 = sumBagTemplateCount(bagAfterFree, "item", 14374);
        REQUIRE_EQ(sendInstantBuy(1603, 5000, "04", "Quà 5000 VND", 4, 2).err, std::string("ok"));
        const auto pushes5k = clientD.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushes5k, "dailyDiscount.normalUpdate") || hasPush(pushes5k, "user.updateUser"));

        REQUIRE_EQ(sendInstantBuy(1606, 249000, "04", "249000 VND mua 8 ngày", 4, 5).err, std::string("ok"));
        const auto pushesPre8 = clientD.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushesPre8, "dailyDiscount.preBuyUpdate") || hasPush(pushesPre8, "user.updateUser"));

        if (sumBagTemplateCount(clientD.callOk("bag.bagInfo"), "item", 14374) < pre14374 + 2) {
            if (clientD.callErr("dailyDiscount.receive", {avInt(3)}) != "ok") {
                REQUIRE_EQ(sendInstantBuy(1604, 9000, "04", "Quà 9000 VND", 4, 3).err, std::string("ok"));
            }
            (void)clientD.drainPushes(40);
        }

        REQUIRE_EQ(sendInstantBuy(1620, 25000, "04", "Quà Ngày", 12, 1).err, std::string("ok"));
        const auto pushesQN = clientD.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushesQN, "activityDailyRecharge2.update") || hasPush(pushesQN, "user.updateUser"));

        REQUIRE_EQ(sendInstantBuy(1619, 249000, "04", "Tam Quốc Chí Tôn Lệnh", 8, 1).err, std::string("ok"));
        const auto pushesQt = clientD.drainPushes(60);
        REQUIRE_TRUE(hasPush(pushesQt, "activityQuarter.update") || hasPush(pushesQt, "user.updateUser"));

        const int64_t goldBeforeCard = clientD.callOk("user.getUser").get("gold")->asInt();
        REQUIRE_EQ(sendInstantBuy(1001, 109000, "01", "Thẻ Tháng", 0, 0,
                                  Amf3Value::makeMap({{"id", avInt(1001)}, {"recharge_type", avInt(2)},
                                                      {"consume_money", avInt(109000)}, {"Stall", avInt(30)},
                                                      {"days", avInt(30)}, {"vip_exp", avInt(300)},
                                                      {"base_reward", avInt(300)}, {"daily_reward", avInt(100)}})).err,
                   std::string("ok"));
        (void)clientD.drainPushes(40);

        REQUIRE_EQ(sendInstantBuy(1004, 25000, "00", "60 Nguyên Bảo", 0, 0,
                                  Amf3Value::makeMap({{"id", avInt(1004)}, {"recharge_type", avInt(1)},
                                                      {"consume_money", avInt(25000)}, {"Stall", avInt(6)},
                                                      {"days", avInt(0)}, {"vip_exp", avInt(60)},
                                                      {"base_reward", avInt(60)}, {"first_reward", avInt(60)},
                                                      {"general_reward", avInt(0)}})).err,
                   std::string("ok"));
        (void)clientD.drainPushes(40);
        REQUIRE_TRUE(clientD.callOk("user.getUser").get("gold")->asInt() > goldBeforeCard);

        auto claimAndCheckItemDelta = [&](const char* method, std::vector<Amf3Value> args, int64_t tid) {
            const int64_t pre = sumBagTemplateCount(clientD.callOk("bag.bagInfo"), "item", tid);
            (void)clientD.callOk(method, std::move(args));
            (void)clientD.drainPushes(40);
            return sumBagTemplateCount(clientD.callOk("bag.bagInfo"), "item", tid) >= pre + 1;
        };
        REQUIRE_TRUE(claimAndCheckItemDelta("dailyDiscount.redeem", {avInt(15), avInt(1)}, 28623));
        REQUIRE_TRUE(claimAndCheckItemDelta("dailyDiscount.recRechargeReward", {avInt(1)}, 21079));
        REQUIRE_TRUE(claimAndCheckItemDelta("firstGift.receiveReward", {avInt(1)}, 27501));

        clientD.disconnect();
        return true;
    });


    suite.run("CrossRepo_19_EventActivityAutoBuyFullMatrix_MainlineAndTM", [&]() {
        const auto tkE = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_event_matrix_e", true);
        RealKestrelWireClient clientE;
        (void)clientE.connectAndEnterGame(tcpHost, tcpPort, tkE, 1, "TriệuVânCppSK");
        (void)clientE.callOk("chat.sendWorld", {avInt(1), avStr("/level 90")});
        (void)clientE.drainPushes(30);

        auto sendBuy = [&](RealKestrelWireClient& cl, const char* rpcMethod, int64_t payId, int64_t payPrice,
                           const std::string& payType, int64_t buyType, int64_t itemId) {
            std::map<std::string, Amf3Value> m{
                {"pay_id", avInt(payId)}, {"pay_id_str", avStr(std::to_string(payId))},
                {"pay_price", avInt(payPrice)}, {"pay_type", avStr(payType)},
                {"product_name", avStr("EventAutoBuy")}, {"buy_type", avInt(buyType)}, {"item_id", avInt(itemId)},
            };
            if (payType == "05") {
                m["extra_data"] = avArr({avInt(itemId), avInt(payId)});
            } else if (buyType > 0 || itemId > 0) {
                m["extra_data"] = avArr({avInt(buyType), avInt(itemId), avInt(payId)});
            }
            Amf3Value mapVal;
            mapVal.kind = Amf3Value::Kind::Map;
            mapVal.fields = std::move(m);
            return cl.callRpcRawArgs(rpcMethod, std::move(mapVal));
        };

        REQUIRE_EQ(sendBuy(clientE, "pay.instantBuy", 1210, 109000, "01", 0, 0).err, std::string("ok"));
        REQUIRE_TRUE(hasPush(clientE.drainPushes(60), "re.monthCard.updateCardInfo"));

        REQUIRE_EQ(sendBuy(clientE, "pay.instantBuy", 1213, 249000, "02", 0, 0).err, std::string("ok"));
        REQUIRE_TRUE(hasPush(clientE.drainPushes(60), "re.monthCard.updateCardInfo"));

        REQUIRE_EQ(sendBuy(clientE, "pay.instantBuy", 1601, 25000, "05", 0, 1).err, std::string("ok"));
        REQUIRE_TRUE(hasPush(clientE.drainPushes(60), "voucher.recharge"));

        const std::vector<std::tuple<int64_t, int64_t, int64_t, const char*>> mainEventPacks = {
            {0, 2, 25000, "activityForwardPurchase.updateForwardPurchase"},
            {5, 2, 49000, "activityDoubleGift.pushNormalPay"},
            {7, 1, 99000, "activityActiveCelebration.update"},
            {10, 3, 99000, "re.crossGuildWar.buyGuildGift"},
            {11, 1, 49000, "activitySoulStoneRecruit.pushNormalPay"},
            {13, 1, 49000, "activityDailyFundDraw.pushNormalPay"},
            {16, 1, 49000, "activityHunShiXiLianAct.pushNormalPay"},
            {17, 1, 49000, "activityClanBattle.buy"},
            {18, 1, 49000, "crossServerRobGrain.pushNormalPay"},
            {19, 1, 49000, "CrossGuildClanBattleBoss.buy"},
            {20, 1, 99000, "activitySecretEdict.pushNormalPay"},
            {21, 1, 99000, "activity8Years.pushNormalPay"},
            {22, 1, 49000, "activityDream.update"},
            {24, 1, 49000, "activityCounsellorXiLian.pushNormalPay"},
            {24, 50, 199000, "activityCounsellorXiLian.activityFundPay"},
            {28, 6, 199000, "activity9Years.pushNormalPay"},
            {29, 1, 199000, "activityBattlePass.pushNormalPay"},
            {30, 1, 49000, "re.activityAllServerGift.buyGift"},
            {32, 1, 349000, "halidomCollection.pushNormalPay"},
            {33, 1, 49000, "activityTopAnimalRecruit.pushNormalPay"},
            {34, 1, 49000, "activityTopAnimalRecharge.update"},
        };
        for (const auto& [bt, iid, price, pushName] : mainEventPacks) {
            REQUIRE_EQ(sendBuy(clientE, "pay.instantBuy", 1600 + bt, price, "04", bt, iid).err, std::string("ok"));
            const auto ps = clientE.drainPushes(60);
            REQUIRE_TRUE(hasPush(ps, pushName));
        }

        for (int64_t bt : {35LL, 36LL, 37LL, 38LL, 39LL, 40LL, 41LL, 42LL}) {
            const auto r = sendBuy(clientE, "pay.instantBuy", bt, 300, "04", bt, (bt == 36) ? 11 : 1);
            REQUIRE_EQ(r.err, std::string("ok"));
            REQUIRE_TRUE(r.ret.get("show_gain_popup") != nullptr && r.ret.get("show_gain_popup")->boolVal);
            (void)clientE.drainPushes(40);
        }

        const auto tkTM = strictGuestHandshake(httpHost, httpPort, "kestrel_cpp_event_matrix_tm_f", true);
        RealKestrelWireClient clientTM;
        (void)clientTM.connectAndEnterGame(tcpHost, tcpPort, tkTM, 1, "TriệuVânCppTM");
        (void)clientTM.callOk("tmUser.enter");
        (void)clientTM.callOk("tmUser.createUser", {avInt(1), avInt(102)});
        (void)clientTM.callOk("tmUser.enter");
        (void)clientTM.drainPushes(30);

        const std::vector<std::tuple<int64_t, int64_t, const char*>> tmEventPacks = {
            {19, 1, "tmCrossGuildClanBattleBoss.buy"},
            {23, 2, "timeMachine.pushNormalPay"},
            {23, 30, "timeMachine.pushNormalPay"},
            {26, 2, "re.TMPloyGift.pushNormalPay"},
            {27, 3, "re.tmCrossGuildWar.buyGuildGift"},
            {31, 1, "tmCrossServerRobGrain.pushNormalPay"},
        };
        for (const auto& [bt, iid, pushName] : tmEventPacks) {
            REQUIRE_EQ(sendBuy(clientTM, "tmPay.instantBuy", 1800 + bt, 99000, "04", bt, iid).err, std::string("ok"));
            const auto ps = clientTM.drainPushes(60);
            REQUIRE_TRUE(hasPush(ps, pushName));
        }

        clientTM.disconnect();
        clientE.disconnect();
        return true;
    });


#if defined(GCLIENT_WITH_LUAJIT_AMF3)
    suite.run("CrossRepo_20_LiveLuaJIT_RealLuaScripts_To_LiveGServer_And_S2CPushCallbacks", [&]() {
        const std::string luaRoot = std::string("/home/spark/enigma_shared/effective-enigma/lua_scripts");
        const auto tkMain = strictGuestHandshake(httpHost, httpPort, "kestrel_live_luajit_sk_main", true);
        RealKestrelWireClient liveMain;
        (void)liveMain.connectAndEnterGame(tcpHost, tcpPort, tkMain, 1, "GiaCátLuaSK");
        (void)liveMain.callOk("chat.sendWorld", {avInt(1), avStr("/level 95")});
        (void)liveMain.drainPushes(30);

        const auto tkTm = strictGuestHandshake(httpHost, httpPort, "kestrel_live_luajit_sk_tm", true);
        RealKestrelWireClient liveTm;
        (void)liveTm.connectAndEnterGame(tcpHost, tcpPort, tkTm, 1, "GiaCátLuaTM");
        (void)liveTm.callOk("tmUser.enter");
        (void)liveTm.callOk("tmUser.createUser", {avInt(1), avInt(102)});
        (void)liveTm.callOk("tmUser.enter");
        (void)liveTm.drainPushes(30);

        lua_State* L = luaL_newstate();
        REQUIRE_TRUE(L != nullptr);
        luaL_openlibs(L);
        luaopen_amf3_extensions(L);

        struct BridgeCtx {
            RealKestrelWireClient* mainCl;
            RealKestrelWireClient* tmCl;
            int mainCount = 0;
            int tmCount = 0;
            int pushCount = 0;
        } bctx{&liveMain, &liveTm};

        auto cBridgeSend = [](lua_State* ls) -> int {
            auto* ctx = static_cast<BridgeCtx*>(lua_touserdata(ls, lua_upvalueindex(1)));
            const bool isTm = lua_toboolean(ls, 1) != 0;
            const char* method = luaL_checkstring(ls, 2);
            const std::string rawAmf(lua_tostring(ls, 3), lua_objlen(ls, 3));
            Amf3Value argVal = decodeAmf3(rawAmf);
            RealKestrelWireClient* cl = isTm ? ctx->tmCl : ctx->mainCl;
            if (isTm) ctx->tmCount++; else ctx->mainCount++;
            const auto resp = cl->callRpcRawArgs(method, std::move(argVal));
            if (resp.err != "ok") {
                return luaL_error(ls, "live gserver returned err=%s for %s", resp.err.c_str(), method);
            }
            const std::string encRet = Amf3Encoder{}.encode(resp.ret);
            lua_pushlstring(ls, encRet.data(), encRet.size());
            const auto pushes = cl->drainPushes(60);
            lua_newtable(ls);
            int idx = 1;
            for (const auto& p : pushes) {
                ctx->pushCount++;
                lua_newtable(ls);
                lua_pushstring(ls, p.callbackName.c_str());
                lua_setfield(ls, -2, "cb");
                const std::string ep = Amf3Encoder{}.encode(p.ret);
                lua_pushlstring(ls, ep.data(), ep.size());
                lua_setfield(ls, -2, "amf");
                lua_rawseti(ls, -2, idx++);
            }
            return 2;
        };

        lua_pushlightuserdata(L, &bctx);
        lua_pushcclosure(L, cBridgeSend, 1);
        lua_setglobal(L, "__LIVE_GSERVER_BRIDGE__");

        const std::string luaScript =
            "local root = [[" + luaRoot + "]]\n"
            "package.path = root .. '/?.lua;' .. root .. '/?/init.lua;' .. package.path\n" +
            std::string(R"LUA(
                local amf3 = require("amf3")
                local pushHandlersMain, pushHandlersTM = {}, {}
                local openedPanels, linkedTargets, rewardsAdded = {}, {}, 0
                local vipExpTotal = 0

                _G.lang = function(k) return tostring(k) end
                _G.CCPoint = function(x, y) return { x = x, y = y } end
                _G.ccp = _G.CCPoint
                _G.CCSize = function(w, h) return { width = w, height = h } end
                _G.CCSizeMake = _G.CCSize
                _G.ccc3 = function(r, g, b) return { r = r, g = g, b = b } end
                _G.Logger = { showTrace = function() end, showWarning = function() end, showFatal = function() end, showError = function() end }
                _G.sendNotification = function() end
                _G.regNotification = function() end
                _G.removeNotification = function() end
                _G.hasNotification = function() return false end

                local BaseDBReader = {}
                BaseDBReader.__index = BaseDBReader
                local mockPayDb = {
                    [1210] = { id = 1210, platform = "vngandroid", is_open = 1, recharge_type = 2, consume_money = 109000, currency = "VND", title = "The Thang", des = "MC", vip_exp = 300, base_reward = 300, daily_reward = 150, days = 30 },
                    [1213] = { id = 1213, platform = "vngandroid", is_open = 1, recharge_type = 4, consume_money = 249000, currency = "VND", title = "The Chi Ton", des = "LC", vip_exp = 680, base_reward = 680, daily_reward = 200, days = 3650 },
                    [1705] = { id = 1705, platform = "vngios", is_open = 1, recharge_type = 5, consume_money = 49000, currency = "VND", title = "Goi SK", des = "SK", vip_exp = 120 },
                    [1959] = { id = 1959, platform = "vngios", is_open = 1, recharge_type = 5, consume_money = 99000, currency = "VND", title = "Goi TM", des = "TM", vip_exp = 240 },
                }
                function BaseDBReader:getRowById(id)
                    local r = mockPayDb[tonumber(id)]
                    if not r then error("missing row") end
                    return r
                end
                function BaseDBReader:getAllIds() return { 1210, 1213, 1705, 1959 } end

                local Class = require("lib.Class")
                for k, fn in pairs(Class) do
                    if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" and BaseDBReader[k] == nil then
                        BaseDBReader[k] = fn
                    end
                end
                local BindableBase = Class:extend("BindableBase")
                function BindableBase:push2FixedTimeRefreshData() end
                function BindableBase:resetState() end
                function BindableBase:bindSetter() end
                function BindableBase:unbindSetter() end
                function BindableBase:removeNoter() end
                function BindableBase:addNoter() end

                package.preload["game.dbReader.BaseDBReader"] = function() return BaseDBReader end
                package.preload["core.BindableData"] = function() return BindableBase end
                package.preload["core.BaseProxy"] = function() return BindableBase end
                package.preload["core.BaseProxy_TM"] = function() return BindableBase end
                package.preload["game.game_TM.core_TM.BaseProxy_TM"] = function() return BindableBase end

                function _G.seeall(parentName)
                    local parent = require(parentName)
                    return function(m)
                        parent:extend_table(m._NAME, m)
                    end
                end
                require("packs.init").installAll()
                package.preload["bootstrap.BootstrapConfig"] = function()
                    return {
                        DEFAULT_SDK_VERSION = "1.0.0",
                        DEFAULT_PLATFORM = "android",
                        DEFAULT_OS = "win32",
                        DEFAULT_GN = "vnsg2",
                        DEFAULT_UUID = "uuid-live",
                        isDesktopRuntime = function() return true end,
                        isDevFallbackEnabled = function() return true end,
                        getHttpBaseUrl = function() return "http://127.0.0.1" end,
                    }
                end

                local function makeLiveNet(isTm, handlerMap)
                    local net = {}
                    function net:ins() return self end
                    function net:regPushCallback(cbName, fn)
                        if cbName then handlerMap[cbName] = fn end
                    end
                    function net:removePushCallback(cbName)
                        if cbName then handlerMap[cbName] = nil end
                    end
                    function net:sendMsg(method, cb, args)
                        local enc = amf3.encode(args)
                        local retAmf, pushes = __LIVE_GSERVER_BRIDGE__(isTm, method, enc)
                        local retTbl = amf3.decode(retAmf)
                        if type(cb) == "function" then cb(retTbl) end
                        for i = 1, #pushes do
                            local p = pushes[i]
                            local h = handlerMap[p.cb] or pushHandlersMain[p.cb] or pushHandlersTM[p.cb] or pushHandlersMain[p.cb] or pushHandlersTM[p.cb] or pushHandlersMain[p.cb] or pushHandlersTM[p.cb] or pushHandlersMain[p.cb] or pushHandlersTM[p.cb]
                            if type(h) == "function" then
                                h(amf3.decode(p.amf))
                            end
                        end
                    end
                    return net
                end

                local PayReader = require("game.dbReader.PayReader")
                local simpleRowReader = {
                    getAllIds = function() return { 1, 2, 3 } end,
                    getInfoById = function(_, id) return { id = tonumber(id) or 1, level = 1, require_lv = 1 } end,
                    getRowById = function(_, id)
                        return {
                            id = tonumber(id) or 1,
                            sort_id = tonumber(id) or 1,
                            price = 30,
                            charge_time = 7,
                            reward = { {2, 0, 100} },
                            buy_reward = { {2, 0, 100} },
                            charge_reward_content = { {2, 0, 100} },
                            limitisnum = 5,
                            vngandroid = 1605,
                            vngios = 1705,
                        }
                    end,
                }

                _G.g = {
                    isSDK = true,
                    isTM = false,
                    util = { dump = function() end, shader = function() end },
                    openSwitchConst = setmetatable({}, { __index = function() return 1 end }),
                    databaseManager = setmetatable({
                        payReader = PayReader,
                        dailyFundDrawChargeReader = simpleRowReader,
                        activityDailyGiftBagReader = simpleRowReader,
                        allServersGiftReader = simpleRowReader,
                        activityEightYearsWarReader = simpleRowReader,
                        activityEightYearsSignReader = simpleRowReader,
                        activityEightYearsTaskReader = simpleRowReader,
                        activityEightYearsChargeReader = simpleRowReader,
                        activityEightYearsPartyReader = { getRowById = function() return nil end },
                        counsellorXilianTaskReader = simpleRowReader,
                        counsellorXilianAchievementReader = simpleRowReader,
                        counsellorXilianRankReader = simpleRowReader,
                        counsellorXilianChargeReader = simpleRowReader,
                        counsellorXilianFundReader = simpleRowReader,
                        counsellorXilianTotalChargeReader = simpleRowReader,
                    }, { __index = function() return simpleRowReader end }),
                    databaseManager_TM = {
                        payReader = PayReader,
                        ployGiftReader = simpleRowReader,
                        timeMachinePloyGiftRechargeReader = simpleRowReader,
                    },
)LUA") + std::string(R"LUA(
                    netConst = {
                        SC_ACTIVITY_TOP_ANIMAL_RECHARGE_UPDATE = "activityTopAnimalRecharge.update",
                        CS_ACTIVITY_TOP_ANIMAL_RECHARGE_GETINFO = "activityTopAnimalRecharge.getInfo",
                        SC_ACT8YEARS_RECHARGE_PUSH_PAY = "activity8Years.pushNormalPay",
                        SC_ACT8YEARS_TASK_REFRESH = "activity8Years.updateTask",
                        SC_DAILYFUNDRAW_PUSH_UPDATE = "activityDailyFundDraw.pushNormalPay",
                        SC_DAILYGIFTBAG_PUSH_UPDATE = "activityDailyRecharge2.update",
                        SC_ACTIVITY_ALLSERVERGIFT_BUYGIFT = "re.activityAllServerGift.buyGift",
                        CS_DAILYFUNDRAW_CHARGEINFO = "activityDailyFundDraw.getChargeInfo",
                        CS_DAILYGIFTBAG_GETINFO = "activityDailyRecharge2.getInfo",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY = "activityCounsellorXiLian.pushNormalPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY = "activityCounsellorXiLian.activityFundPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA = "activityCounsellorXiLian.pushTask",
                        CS_DAILYFUNDRAW_CHARGEINFO = "activityDailyFundDraw.getChargeInfo",
                        CS_DAILYGIFTBAG_GETINFO = "activityDailyRecharge2.getInfo",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY = "activityCounsellorXiLian.pushNormalPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY = "activityCounsellorXiLian.activityFundPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA = "activityCounsellorXiLian.pushTask",
                        CS_DAILYFUNDRAW_CHARGEINFO = "activityDailyFundDraw.getChargeInfo",
                        CS_DAILYGIFTBAG_GETINFO = "activityDailyRecharge2.getInfo",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY = "activityCounsellorXiLian.pushNormalPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY = "activityCounsellorXiLian.activityFundPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA = "activityCounsellorXiLian.pushTask",
                        CS_DAILYFUNDRAW_CHARGEINFO = "activityDailyFundDraw.getChargeInfo",
                        CS_DAILYGIFTBAG_GETINFO = "activityDailyRecharge2.getInfo",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY = "activityCounsellorXiLian.pushNormalPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY = "activityCounsellorXiLian.activityFundPay",
                        SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA = "activityCounsellorXiLian.pushTask",
                    },
                    netConst_TM = {
                        SC_TIME_MACHINE_PLOY_GIFT = "re.TMPloyGift.pushNormalPay",
                        CS_TIME_MACHINE_PLOY_GIFT_GETINFO = "tmPloyGift.getInfo",
                    },
                    noteConst = {},
                    noteConst_TM = {},
                    panelNameConst = { vipPanel = "vipPanel", activityPanel = "activityPanel", gainItemListInfoPanel = "gainItemListInfoPanel" },
                    panelNameConst_TM = { vipPanel = "tmVipPanel", gainItemListInfoPanel = "tmGainItemListInfoPanel" },
                    linkTargetTypeConst = { TARGET_TYPE_RECHARGE = 999 },
                    festivalConst = { ACTIVITY_TOPANIMAL_RECHARGE = 1, ACTIVITY_8YEARS = 2 },
                    festivalManager = {
                        isOpen = function() return true end,
                        getDb = function() return simpleRowReader end,
                    },
                    actEightYearsRedManager = { updateRedPoint = function() end },
                    timerManager = {
                        addTimer = function(_, _, _, fn) if type(fn) == "function" then fn() end; return 1 end,
                        removeTimer = function() end,
                    },
                    rewardManager = { addRewardsByFixTb = function() rewardsAdded = rewardsAdded + 1 end },
                    rewardManager_TM = { addRewardsByFixTb = function() rewardsAdded = rewardsAdded + 1 end },
                    timeManager = { getServerTime = function() return 1700005000 end },
                    timeUtil = { getToday0AmTimeStamp = function() return 1700000000 end },
                    alertSuspend = { showAlert = function() end },
                    alertManager = { showAlert = function() end },
                    moduleManager = {
                        open = function(p, arg) table.insert(openedPanels, { panel = p, arg = arg }); return true end,
                        close = function() end,
                    },
                    linkTargetManager = {
                        link = function(_, t) table.insert(linkedTargets, t) end,
                    },
                    mainData = {
                        openSwitchData = { isAlreadyOpen = function() return true end },
                        userdata = {
                            platform = "vnsg2",
                            vip = 1,
                            gold = 500,
                            gold_recharge_accum_all = 0,
                            addVipExp = function(_, e) vipExpTotal = vipExpTotal + (tonumber(e) or 0) end,
                            getActivity_8years_score = function() return 100 end,
                        },
                        bagData = { getNumByTempId = function() return 0 end },
                    },
                    mainData_TM = {
                        userdata = {
                            platform = "vnsg2",
                            vip = 1,
                            gold = 500,
                            addVipExp = function(_, e) vipExpTotal = vipExpTotal + (tonumber(e) or 0) end,
                        },
                        bagData = { getNumByTempId = function() return 0 end },
                    },
                }
                _G.g.network = makeLiveNet(false, pushHandlersMain)
                _G.g.network_TM = makeLiveNet(true, pushHandlersTM)
                _G.g.SDKUtil = require("utils.SDKUtil")

                require("packs.mod_actTopAnimalRecharge")
                local topProxy = require("game.modules.actTopAnimalRecharge.ActTopAnimalRechargeProxy"):ins()
                _G.g.SDKUtil.pay("1605", "49000", "04", "TopAnimalGift", "VND", "", {34, 2, 1605})
                assert(topProxy.buy_info and topProxy.buy_info["2"] == 1, "TopAnimal buy_info['2'] must update via live S2C push!")

                require("packs.tm_ployGiftRecharge")
                local tmPloyProxy = require("game.game_TM.modules_TM.ployGiftRecharge.PloyGiftRechargeProxy"):ins()
                _G.g.SDKUtil.pay("1859", "99000", "04", "TMPloyGift", "VND", "", {26, 2, 1859})
                assert(tmPloyProxy.buy_info and tmPloyProxy.buy_info["2"] == 1, "TMPloyGift buy_info['2'] must update via live S2C push!")

                package.preload["ui.BaseUI"] = function() return BindableBase end
                package.preload["ui.BasePanel"] = function() return BindableBase end
                package.preload["ui.BaseListViewCell"] = function() return BindableBase end
                package.preload["game.gamedata.base.BaseFestivalActivityData"] = function() return BindableBase end
                package.preload["game.gamedata.base.BaseActivityXilianData"] = function() return BindableBase end
                package.preload["game.gamedata.base.BaseSingleRechargeData"] = function() return BindableBase end

                local eightData = require("game.gamedata.ActEightYearsData"):new()
                assert(eightData.baseData ~= nil, "ActEightYearsData:ctor must eagerly initialize baseData for lazy S2C push!")
                _G.g.SDKUtil.pay("1605", "49000", "04", "EightYearsGift", "VND", "", {21, 1, 1605})
                assert(eightData.baseData._giftRecord and eightData.baseData._giftRecord["1"] == 1, "ActEightYearsData baseData._giftRecord['1'] must update via live S2C push!")

                local dfdCharge = require("game.gamedata.ActDailyFundDrawChargeData"):new()
                _G.g.SDKUtil.pay("1605", "49000", "04", "DailyFundDrawCharge", "VND", "", {13, 2, 1605})
                assert(dfdCharge:getBuyList(2) == 1, "ActDailyFundDrawChargeData buyNumList['2'] must update via live S2C push!")

                local dgbData = require("game.gamedata.ActDailyGiftBagData"):new()
                _G.g.SDKUtil.pay("1605", "25000", "04", "DailyGiftBag", "VND", "", {12, 1, 1605})
                assert(dgbData:getRewardNum(1) == 1, "ActDailyGiftBagData getReward['1'] must update via live S2C push!")

                local cxData = require("game.gamedata.ActivityCounsellorxilianActData"):new()
                _G.g.SDKUtil.pay("1605", "49000", "04", "CounsellorGift", "VND", "", {24, 2, 1605})
                assert(cxData._data.gift_list["2"] == 1, "ActivityCounsellorxilianActData gift_list['2'] must update via live S2C push!")
                _G.g.SDKUtil.pay("1605", "199000", "04", "CounsellorFund", "VND", "", {24, 50, 1605})
                assert(cxData:getFunCharge() == true, "ActivityCounsellorxilianActData fund_high must unlock via live S2C push!")

                require("packs.shared_methods_07"); require("packs.shared_methods_09"); require("packs.shared_methods_10")
                local SAll = require("packs.init").S
                local S7, S9, S10 = SAll, SAll, SAll
                S7[4776]({ id = 1, charge_require = 30, onGet = function() end })["Button_recharge"]()
                S9[6641]({ btnType = 3, day = 1, charge_require = 6, recharge_gold = 0 })
                S9[6750]({ _cur_type = 1, _proxy = { getOpenTime = function() return 1700000000 end, getDbReader = function() return simpleRowReader end } })
                S10[6886]({ _status = 1, data = { id = 1, type = 3, target_num = 6 } })
                S10[7128]({ day = 1, rechargeNum = 6 })["Button_go"]()

                assert(vipExpTotal > 0 and rewardsAdded >= 3, "Live S2C push callbacks must grant rewards and VIP exp!")
                for _, op in ipairs(openedPanels) do
                    assert(op.panel ~= "vipPanel" and op.panel ~= "tmVipPanel", "No event recharge button may open vipPanel!")
                end
                assert(#linkedTargets == 0, "No event recharge button may redirect to TARGET_TYPE_RECHARGE!")
            )LUA");

        lua_getglobal(L, "debug");
        lua_getfield(L, -1, "traceback");
        lua_remove(L, -2);
        if (luaL_loadstring(L, luaScript.c_str()) != 0 || lua_pcall(L, 0, 0, -2) != 0) {
            const std::string err = lua_tostring(L, -1) ? lua_tostring(L, -1) : "unknown lua error";
            lua_close(L);
            std::fprintf(stderr, "CrossRepo_20 Lua error: %s\n", err.c_str());
            REQUIRE_TRUE(false);
        }
        lua_close(L);

        REQUIRE_TRUE(bctx.mainCount >= 7);
        REQUIRE_TRUE(bctx.tmCount >= 1);
        REQUIRE_TRUE(bctx.pushCount >= 8);

        liveTm.disconnect();
        liveMain.disconnect();
        return true;
    });

    suite.run("CrossRepo_21_CostumeChestsBothRealmsAndCategories_LiveLuaJIT_And_GServer", [&]() {
        const std::string luaRoot = std::string("/home/spark/enigma_shared/effective-enigma/lua_scripts");
        const auto tkMain = strictGuestHandshake(httpHost, httpPort, "kestrel_live_costume_main_21", true);
        RealKestrelWireClient liveMain;
        (void)liveMain.connectAndEnterGame(tcpHost, tcpPort, tkMain, 1, "ChủCôngTrang");
        for (const char* gm : {
                 "/level 95",
                 "/gold 50000",
                 "/item 20066 1",
                 "/item 28937 1",
                 "/item 28689 1",
                 "/item 20070 1",
                 "/item 20491 2",
                 "/item 20087 1",
                 "/item 29000 1",
             }) {
            (void)liveMain.callOk("chat.sendWorld", {avInt(1), avStr(gm)});
        }
        (void)liveMain.drainPushes(80);

        const auto tkTm = strictGuestHandshake(httpHost, httpPort, "kestrel_live_costume_tm_21", true);
        RealKestrelWireClient liveTm;
        (void)liveTm.connectAndEnterGame(tcpHost, tcpPort, tkTm, 1, "ThờiKhôngTrang");
        (void)liveTm.callOk("tmUser.enter");
        (void)liveTm.callOk("tmUser.createUser", {avInt(1), avInt(102)});
        (void)liveTm.callOk("tmUser.enter");
        for (const char* gm : {
                 "/level 95",
                 "/item 28722 1",
                 "/item 28929 1",
                 "/item 20539 1",
                 "/item 20413 1",
                 "/item 20554 1",
             }) {
            (void)liveTm.callOk("tmChat.sendWorld", {avInt(1), avStr(gm)});
        }
        (void)liveTm.drainPushes(80);

        lua_State* L = luaL_newstate();
        REQUIRE_TRUE(L != nullptr);
        luaL_openlibs(L);
        luaopen_amf3_extensions(L);

        struct BridgeCtx21 {
            RealKestrelWireClient* mainCl;
            RealKestrelWireClient* tmCl;
            int mainRpcs = 0;
            int tmRpcs = 0;
            int pushesDelivered = 0;
        } bctx{&liveMain, &liveTm};

        auto cBridgeSend = [](lua_State* ls) -> int {
            auto* ctx = static_cast<BridgeCtx21*>(lua_touserdata(ls, lua_upvalueindex(1)));
            const bool isTm = lua_toboolean(ls, 1) != 0;
            const char* method = luaL_checkstring(ls, 2);
            const std::string rawAmf(lua_tostring(ls, 3), lua_objlen(ls, 3));
            Amf3Value argVal = decodeAmf3(rawAmf);
            RealKestrelWireClient* cl = isTm ? ctx->tmCl : ctx->mainCl;
            if (isTm) ctx->tmRpcs++; else ctx->mainRpcs++;
            const auto resp = cl->callRpcRawArgs(method, std::move(argVal));
            if (resp.err != "ok") {
                return luaL_error(ls, "live gserver returned err=%s for %s", resp.err.c_str(), method);
            }
            const std::string encRet = Amf3Encoder{}.encode(resp.ret);
            lua_pushlstring(ls, encRet.data(), encRet.size());
            const auto pushes = cl->drainPushes(60);
            lua_newtable(ls);
            int idx = 1;
            for (const auto& p : pushes) {
                ctx->pushesDelivered++;
                lua_newtable(ls);
                lua_pushstring(ls, p.callbackName.c_str());
                lua_setfield(ls, -2, "cb");
                const std::string ep = Amf3Encoder{}.encode(p.ret);
                lua_pushlstring(ls, ep.data(), ep.size());
                lua_setfield(ls, -2, "amf");
                lua_rawseti(ls, -2, idx++);
            }
            return 2;
        };

        lua_pushlightuserdata(L, &bctx);
        lua_pushcclosure(L, cBridgeSend, 1);
        lua_setglobal(L, "__LIVE_COSTUME_BRIDGE__");

        const std::string luaScript =
            "local root = [[" + luaRoot + "]]\npackage.path = root .. \"/?.lua;\" .. root .. \"/?/init.lua;\" .. package.path\n" +
            std::string(R"LUA(
                local amf3 = require("amf3")
                local pushHandlers = {}
                local noteListeners = {}
                local openedPanels = {}

                _G.TOUCH_EVENT_ENDED = 2
                package.preload["bootstrap.BootstrapConfig"] = function()
                    return {
                        DEFAULT_SDK_VERSION = "1.0.0",
                        DEFAULT_PLATFORM = "android",
                        DEFAULT_OS = "win32",
                        DEFAULT_GN = "vnsg2",
                        DEFAULT_UUID = "uuid-live",
                        isDesktopRuntime = function() return true end,
                        isDevFallbackEnabled = function() return true end,
                        getHttpBaseUrl = function() return "http://127.0.0.1" end,
                    }
                end
                require("config.FunctionConfig")
                _G.lang = function(k) return tostring(k) end
                _G.toarray = function(t)
                    if type(t) ~= "table" then return {} end
                    local out = {}
                    for k, v in pairs(t) do out[tonumber(k) or k] = v end
                    return out
                end
                _G.CCPoint = function(x, y) return { x = x, y = y } end
                _G.ccp = _G.CCPoint
                _G.CCSize = function(w, h) return { width = w, height = h } end
                _G.ccc3 = function(r, g, b) return { r = r, g = g, b = b } end
                _G.AudioEngine = { playEffectByID = function() end }
                _G.Logger = { showTrace = function() end, showWarning = function() end, showFatal = function() end, showError = function() end }
                _G.tolua = { isnull = function() return false end }
                _G.regNotification = function(name, fn, obj)
                    if not name or not fn then return end
                    noteListeners[name] = noteListeners[name] or {}
                    table.insert(noteListeners[name], { fn = fn, obj = obj })
                end
                _G.removeNotification = function(name, obj)
                    if not name or not noteListeners[name] then return end
                    local kept = {}
                    for _, entry in ipairs(noteListeners[name]) do
                        if entry.obj ~= obj then table.insert(kept, entry) end
                    end
                    noteListeners[name] = kept
                end
                _G.hasNotification = function(name, obj)
                    for _, entry in ipairs(noteListeners[name] or {}) do
                        if entry.obj == obj then return true end
                    end
                    return false
                end
                _G.sendNotification = function(name, data)
                    for _, entry in ipairs(noteListeners[name] or {}) do
                        entry.fn(entry.obj, { name = name, data = data })
                    end
                end

                local function makeMockWidget()
                    local w = { _visible = true, _children = {}, _x = 0, _y = 0, _text = "" }
                    function w:addChild(c) table.insert(self._children, c) end
                    function w:addNode(c) table.insert(self._children, c) end
                    function w:removeChild() end
                    function w:removeFromParentAndCleanup() end
                    function w:removeAllChildrenWithCleanup() self._children = {} end
                    function w:removeAllChildren() self._children = {} end
                    function w:removeAllNodes() self._children = {} end
                    function w:pushBackCustomItem(c) table.insert(self._children, c) end
                    function w:setInnerContainerSize() end
                    function w:getInnerContainerSize() return { width = 100, height = 100 } end
                    function w:jumpToTop() end
                    function w:runAction() end
                    function w:stopAllActions() end
                    function w:setOpacity() end
                    function w:setVisible(v)
                        assert(type(v) == "boolean", "CCNode:setVisible requires boolean, got " .. type(v))
                        self._visible = v
                    end
                    function w:isVisible() return self._visible end
                    function w:setPosition(pt) if type(pt) == "table" then self._x = pt.x or 0; self._y = pt.y or 0 end end
                    function w:setPositionX(x) self._x = x end
                    function w:setPositionY(y) self._y = y end
                    function w:getPosition() return self._x, self._y end
                    function w:getPositionX() return self._x end
                    function w:getPositionY() return self._y end
                    function w:setAnchorPoint() end
                    function w:setScale(sc) self._scale = sc or 1 end
                    function w:getScale() return self._scale or 1 end
                    function w:convertToWorldSpace(pt) return pt or { x = 0, y = 0 } end
                    function w:convertToNodeSpace(pt) return pt or { x = 0, y = 0 } end
                    function w:getParent() return nil end
                    function w:setSize() end
                    function w:getSize() return { width = 100, height = 30 } end
                    function w:getContentSize() return { width = 100, height = 30 } end
                    function w:loadTexture() end
                    function w:loadTextureNormal() end
                    function w:ignoreContentAdaptWithSize() end
                    function w:setText(t)
                        assert(type(t) == "string" or type(t) == "number", "Label:setText expected string/number, got " .. type(t))
                        self._text = tostring(t)
                    end
                    function w:getStringLength() return #self._text end
                    function w:setFontSize() end
                    function w:setColor() end
                    function w:setTextHorizontalAlignment() end
                    function w:enableTitleStroke() end
                    function w:setTitleOffsetY() end
                    function w:setTitleText() end
                    function w:setTouchEnabled() end
                    function w:addTouchEventListener() end
                    function w:addEvent() end
                    function w:addTouchBeginSoundMap() end
                    function w:setZOrder() end
                    function w:play() end
                    function w:playArmature() end
                    function w:dispose() end
                    return setmetatable(w, { __index = function(tbl, k) local fn = function() return tbl end; rawset(tbl, k, fn); return fn end })
                end
                for _, clsName in ipairs({ "CCNode", "CCSprite", "CCLayer", "CCLayerColor", "CCLabelTTF", "TouchGroup", "Widget", "ImageView", "Label", "Layout", "Button", "CheckBox", "ScrollView", "ListView", "PageView", "LoadingBar", "Slider", "TextField", "RichText" }) do
                    _G[clsName] = { create = makeMockWidget }
                end
                _G.CCDirector = {
                    sharedDirector = function()
                        return {
                            getRunningScene = function() return makeMockWidget() end,
                            getWinSize = function() return { width = 1136, height = 640 } end,
                            getVisibleSize = function() return { width = 1136, height = 640 } end,
                            getVisibleOrigin = function() return { x = 0, y = 0 } end,
                            getScheduler = function()
                                return {
                                    scheduleScriptFunc = function(_, fn) if type(fn) == "function" then fn(0.016) end return 1 end,
                                    unscheduleScriptEntry = function() end,
                                    setTimeScale = function() end,
                                }
                            end,
                        }
                    end,
                }
                _G.CCArray = {
                    create = function()
                        local arr = { _items = {} }
                        function arr:addObject(o) table.insert(self._items, o) end
                        function arr:count() return #self._items end
                        return arr
                    end,
                }
                _G.CCCallFunc = { create = function(_, fn) local cb = type(_) == "function" and _ or fn; if type(cb) == "function" then cb() end; return {} end }
                _G.CCCallFuncN = _G.CCCallFunc
                for _, actCls in ipairs({ "CCSequence", "CCSpawn", "CCDelayTime", "CCScaleTo", "CCScaleBy", "CCFadeIn", "CCFadeOut", "CCFadeTo", "CCMoveTo", "CCMoveBy", "CCRepeatForever", "CCEaseBackOut", "CCEaseSineOut", "CCEaseExponentialOut" }) do
                    _G[actCls] = { create = function() return {} end, createWithTwoActions = function() return {} end }
                end


                local Class = require("lib.Class")
                local BindableBase = Class:extend("BindableBase")
                function BindableBase:ctor() self._children = {} end
                function BindableBase:addWidget() end
                function BindableBase:addChild() end
                function BindableBase:addNode() end
                function BindableBase:removeChild() end
                function BindableBase:removeFromParentAndCleanup() end
                function BindableBase:setSize() end
                function BindableBase:getSize() return { width = 100, height = 100 } end
                function BindableBase:setPosition() end
                function BindableBase:setOutSideClose() end
                function BindableBase:setBlackBg() end
                function BindableBase:setVisible() end
                function BindableBase:setTouchEnabled() end
                function BindableBase:setAnchorPoint() end
                function BindableBase:setScale() end
                function BindableBase:getScale() return 1 end
                function BindableBase:runAction() end
                function BindableBase:stopAllActions() end
                function BindableBase:close() self._closed = true end
                function BindableBase:dispose() end
                function BindableBase:setData(d, idx) self._data = d; self._index = idx end
                function BindableBase:push2FixedTimeRefreshData() end

                require("packs.init").installAll()
                local function setMockMod(names, val)
                    for _, n in ipairs(names) do
                        package.loaded[n] = val
                        package.preload[n] = function() return val end
                    end
                end
                setMockMod({
                    "core.BindableData", "core/BindableData",
                    "core.BaseProxy", "core/BaseProxy",
                    "core.BaseProxy_TM", "core/BaseProxy_TM",
                    "game.game_TM.core_TM.BaseProxy_TM", "game/game_TM/core_TM/BaseProxy_TM",
                    "ui.BaseUI", "ui/BaseUI",
                    "ui.BasePanel", "ui/BasePanel",
                    "ui.BaseListViewCell", "ui/BaseListViewCell",
                }, BindableBase)
                setMockMod({ "ui.UIEffectUtil", "ui/UIEffectUtil" }, setmetatable({
                    playArmature = function() return makeMockWidget() end,
                    playArmatureOnce = function() return makeMockWidget() end,
                }, {
                    __index = function()
                        return function(...)
                            for i = 1, select("#", ...) do
                                local v = select(i, ...)
                                if type(v) == "function" then v() end
                            end
                            return makeMockWidget()
                        end
                    end,
                }))
                do
                    local A = Class:extend("LVA")
                    function A:regUI(_, cls) self._cls = cls; self._cells = {} end
                    function A:setBoundariesGap() end
                    function A:setTouchMovedEnabled() end
                    function A:resetData(list)
                        self._cells = {}
                        for i, item in ipairs(list or {}) do
                            local cell = self._cls:new()
                            cell:setData(item, i)
                            self._cells[i] = cell
                        end
                    end
                    setMockMod({ "ui.ListViewWithBaseCellAdapter", "ui/ListViewWithBaseCellAdapter" }, A)
                end
                do
                    local P = Class:extend("PN")
                    function P:regUI() end
                    function P:regPageInfo(mx, cur) self._max = mx; self._cur = cur or 1 end
                    function P:setCurrentPage(c) self._cur = c end
                    function P:getCurrentPage() return self._cur or 1 end
                    setMockMod({ "ui.PageNavigatorUI", "ui/PageNavigatorUI" }, P)
                end
                do
                    local R = Class:extend("AdRp")
                    function R:setLeafCheckCallback() end
                    function R:addChild() end
                    function R:refreshState() end
                    function R:getState() return false end
                    setMockMod({ "game.struct.redPoint.AdRpNode", "game/struct/redPoint/AdRpNode" }, R)
                end
                setMockMod({
                    "game.modules.heroFormation.FormationTipUtil", "game/modules/heroFormation/FormationTipUtil",
                    "game.game_TM.modules_TM.heroFormation.FormationTipUtil", "game/game_TM/modules_TM/heroFormation/FormationTipUtil",
                }, { showFcTip = function() end })

                function _G.seeall(parentName)
                    local parent = require(parentName)
                    return function(m) parent:extend_table(m._NAME, m) end
                end
)LUA") + std::string(R"LUA(
                local function makeNet(isTm)
                    local net = { mContext = pushHandlers }
                    function net:ins() return self end
                    function net:hasPushCallback(cbName) return pushHandlers[cbName] ~= nil end
                    function net:regPushCallback(cbName, fn) if cbName then pushHandlers[cbName] = fn end end
                    function net:removePushCallback(cbName) if cbName then pushHandlers[cbName] = nil end end
                    function net:sendMsg(method, cb, args)
                        local enc = amf3.encode(args or {})
                        local retAmf, pushes = __LIVE_COSTUME_BRIDGE__(isTm, method, enc)
                        for i = 1, #pushes do
                            local p = pushes[i]
                            local h = pushHandlers[p.cb]
                            if type(h) == "function" then
                                h(amf3.decode(p.amf))
                            end
                        end
                        local retTbl = amf3.decode(retAmf)
                        if type(cb) == "function" then cb(retTbl) end
                    end
                    return net
                end

                local function makeReader(rows)
                    return {
                        getAllIds = function()
                            local ids = {}
                            for k in pairs(rows) do table.insert(ids, k) end
                            table.sort(ids)
                            return ids
                        end,
                        checkHasId = function(_, id) return rows[tonumber(id)] ~= nil end,
                        getRowById = function(_, id) return rows[tonumber(id)] end,
                        getName = function(_, id) local r = rows[tonumber(id)]; return r and r.name or "Res" end,
                        getQualityById = function(_, id) local r = rows[tonumber(id)]; return r and r.quality end,
                    }
                end

                local mainFashions = {
                    [20] = { id = 20, name = "Thời Trang Sơ Khởi", quality = 6, icon = { "f20_m", "f20_f" }, is_infinite = 1 },
                    [39] = { id = 39, name = "Thời Trang Ám Kim", quality = 8, icon = { "f39_m", "f39_f" }, is_infinite = 1 },
                    [50] = { id = 50, name = "Ám Kim Bá Vương", quality = 8, icon = { "f50_m", "f50_f" }, is_infinite = 1 },
                    [79] = { id = 79, name = "Tử Kim Chiến Thần", quality = 9, icon = { "f79_m", "f79_f" }, is_infinite = 1 },
                    [90] = { id = 90, name = "Thái Kim Cửu Tiêu", quality = 10, icon = { "f90_m", "f90_f" }, is_infinite = 1 },
                    [112] = { id = 112, name = "Long Ngự Cửu Tiêu", quality = 11, icon = { "f112_m", "f112_f" }, is_infinite = 1 },
                }
                local tmFashions = {
                    [50] = mainFashions[50],
                    [79] = mainFashions[79],
                }
                local mainHeroDresses = {
                    [103] = { id = 103, name = "Điển Tàng Triệu Vân", quality = 8, head_pic = "hd103", dress_type = 1, is_heroStory = 1, recycle_res = {{2,0,100}}, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                    [139] = { id = 139, name = "Trân Phẩm Lữ Bố", quality = 10, head_pic = "sk139", dress_type = 4, heroSkin_dressStar_open = 1, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                    [141] = { id = 141, name = "Điển Tàng Quan Vũ", quality = 9, head_pic = "hd141", dress_type = 1, is_heroStory = 1, recycle_res = {{2,0,100}}, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                    [142] = { id = 142, name = "Trân Phẩm Tào Tháo", quality = 11, head_pic = "sk142", dress_type = 4, heroSkin_dressStar_open = 1, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                    [146] = { id = 146, name = "Trân Phẩm Chu Du", quality = 11, head_pic = "sk146", dress_type = 4, heroSkin_dressStar_open = 1, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                    [147] = { id = 147, name = "Trân Phẩm Gia Cát", quality = 11, head_pic = "sk147", dress_type = 4, heroSkin_dressStar_open = 1, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 },
                }
                local tmHeroDresses = {
                    [103] = mainHeroDresses[103],
                }
                local heroTitles = {
                    [1] = { id = 1, name = "Danh Hiệu Vô Song", hero_name = "Lữ Bố", quality = 7, type = 1, equip_attr = {}, open_attr = {}, recycle = {{2,0,50}} },
                    [23] = { id = 23, name = "Danh Hiệu Thần Tướng", hero_name = "Triệu Vân", quality = 8, type = 1, equip_attr = {}, open_attr = {}, recycle = {{2,0,50}} },
                    [212] = { id = 212, name = "Danh Hiệu Hiếm 212", hero_name = "Quan Vũ", quality = 8, type = 1, equip_attr = {}, open_attr = {}, recycle = {{2,0,50}} },
                }
                local headFrames = {
                    [1] = { id = 1, avatar_box_name = "Khung Chí Tôn", avatar_box_quality = 7, avatar_box_type = 2, avatar_box_class = 3, avatar_box_source = "eff_frame_1", avatar_box_des = "Khung động" },
                    [10] = { id = 10, avatar_box_name = "Khung Bá Vương", avatar_box_quality = 8, avatar_box_type = 2, avatar_box_class = 3, avatar_box_source = "eff_frame_10", avatar_box_des = "Khung động" },
                    [37] = { id = 37, avatar_box_name = "Khung Bá Vương 37", avatar_box_quality = 8, avatar_box_type = 2, avatar_box_class = 3, avatar_box_source = "eff_frame_37", avatar_box_des = "Khung động" },
                }
                setmetatable(mainFashions, { __index = function(_, id) return { id = id, name = "Fashion_" .. tostring(id), quality = 8, icon = { "f_m", "f_f" }, is_infinite = 1 } end })
                setmetatable(mainHeroDresses, { __index = function(_, id) return { id = id, name = "HeroDress_" .. tostring(id), quality = 9, head_pic = "hd", dress_type = (tonumber(id) and tonumber(id) >= 135) and 4 or 1, heroSkin_dressStar_open = 1, base_attr = {}, grow_attr = {}, strength_gift = {}, star_attr = {}, star_attr2 = {}, star_limit = 5, level_limit = 50 } end })
                setmetatable(heroTitles, { __index = function(_, id) return { id = id, name = "Title_" .. tostring(id), hero_name = "Tướng", quality = 7, type = 1, equip_attr = {}, open_attr = {}, recycle = {{2,0,50}} } end })
                setmetatable(headFrames, { __index = function(_, id) return { id = id, avatar_box_name = "Frame_" .. tostring(id), avatar_box_quality = 7, avatar_box_type = 2, avatar_box_class = 3, avatar_box_source = "eff", avatar_box_des = "Khung" } end })


                local priceTypeConst = require("game.consts.PriceTypeConst")

                _G.g = {
                    isTM = false,
                    config = { fixSize = { width = 1136, height = 640 }, screenSize = { width = 1136, height = 640 }, designSize = { width = 1136, height = 640 } },
                    resPathConst = { Icon = "gameImage/icon/", Frame = "jsonUI/publicSource/frame/", PublicSource = "jsonUI/publicSource/", PublicSourceIcon = "jsonUI/publicSource/icon/", PublicWordSource = "jsonUI/publicSource/word/" },
                    headFrameConst = { HEADFRAME_TYPE_VIP = 1, HEADFRAME_TYPE_KING = 2, HEADFRAME_TYPE_ACTIVITY = 3, HEADFRAME_RES_TYPE_IMAGE = 1, HEADFRAME_RES_TYPE_EFFECT = 2 },
                    modelConst = { MT_NORMALEFFECT = 1 },
                    priceTypeConst = priceTypeConst,
                    itemIconSizeTypeConst = { ITEM_ICON_TYPE_100 = 100, ITEM_ICON_TYPE_80 = 80, SMALL_ICON = 50 },
                    itemQualityConst = {
                        ITEN_QUALITY_WHITE = 1, ITEN_QUALITY_GREEN = 2, ITEN_QUALITY_BLUE = 3, ITEN_QUALITY_PURPLE = 4,
                        ITEN_QUALITY_ORANGE = 5, ITEN_QUALITY_RED = 6, ITEN_QUALITY_GOLD = 7, ITEN_QUALITY_DARK_GOLD = 8,
                        ITEN_QUALITY_PURPLE_GOLD = 9, ITEN_QUALITY_COLOR_GOLD = 10, ITEN_QUALITY_TRAY_GOLD = 11,
                        ITEN_QUALITY_GILD_GOLD = 12, ITEN_QUALITY_IRON_GOLD = 13,
                    },
                    itemConsts = { ITEM_TYPE_DIRECT = 2, ITEM_TYPE_HEROFRAGMENT = 3, ITEM_TYPE_TREASUREFRAGMENT = 4, ITEM_TYPE_FRAGMENT = 5, ITEM_TYPE_AWAKE_FRAGMENT = 6, ITEM_TYPE_SPIRIT = 7 },
                    bagConsts = { USEMAXTYPE = { EXP = 1 } },
                    soundConst = { SOUND_SELECTED = 1, SOUND_UI_NORMAL_CLICK = 2, SOUND_BAG_OPEN_GRID_BTN = 3, SOUND_CHAT_SEND_BTN = 4, SOUND_GAIN = 5, SOUND_RAFFLE_TEN = 6 },
                    qualityColourConst = { getColourByQualityId = function(q) assert(type(q) == "number", "quality must be number"); return 255, 255, 255 end, getFrameBgByQualityId = function() return "bg.png" end, getFrameByQualityId = function() return "fr.png" end },
                    openSwitchConst = { NODE_112 = 112, NODE_246 = 246, NODE_100 = 100 },
                    menuConst = { NOTE_MAIN_MENU_SHOW_RED_POINT = "rp", MAIN_MENU_WUJIANG = "wj" },
                    menuConst_TM = { NOTE_MAIN_MENU_SHOW_RED_POINT = "tm_rp", MAIN_MENU_WUJIANG = "tm_wj" },
                    SDKUtil = { getAppleReviewState = function() return false end, showInAppComment = function() end },
                    baseJsonUI = { new = function() local p = makeMockWidget(); p.getUIByName = function() return makeMockWidget() end; return p end },
                    actionDisplayManager = { getActionSprite = function() return makeMockWidget() end },
                    assetManager = { loadRes = function() end, removeRes = function() end },
                    timerManager = { addTimer = function() return 1 end, removeTimer = function() end },
                    timeManager = { getServerTime = function() return 1700005000 end },
                    tipsManager = { showAttributeChangeTips = function() end },
                    guideManager = { register = function() end, unregister = function() end },
                    fullScreenTipsManager = { ITEM_TYPE = 1, regNode = function() end },
                    fullScreenTipsManager_TM = { ITEM_TYPE = 1, regNode = function() end },
                    floatTipsManager = { regNode = function() end },
                    floatTipsManager_TM = { regNode = function() end },
                    alertSuspend = { showAlert = function() end },
                    alertManager = { showAlert = function(_, _, cb) if cb then cb() end end },
                    rewardManager = { addRewardsByFixTb = function() end },
                    rewardManager_TM = { addRewardsByFixTb = function() end },
                    attrUtil = { getAttrMap = function() return {} end, addAttrs = function() end, getAttrList = function() return {} end },
                    moduleManager = {
                        open = function(p, arg) table.insert(openedPanels, { panel = p, arg = arg }); return true end,
                        close = function() end,
                    },
                    util = {
                        addLabelStroke = function() end,
                        addLabelStrokeHex = function() end,
                        getColorBgPathByQuality = function() return "qbg.png" end,
                        performWithDelay = function(_, a1, a2) local fn = type(a2) == 'function' and a2 or a1; if type(fn) == 'function' then fn() end end,
                    },
                    netConst = {
                        CS_BAG_USE_ITEM = "exchange.useItemInBag",
                        CS_HEROSKIN_GETALLHEROSKIN = "heroSkin.getAllHeroSkin",
                        SC_HEROSKIN_PUSH_ADD = "re.heroSkin.addSkin",
                        SC_HERO_TITLE_ACHIEVEMENT_CHG = "re.heroTitle.getNewHeroTitle",
                        SC_USER_UPDATEUSER = "user.updateUser",
                        CS_HEADFRAME_CHANGE = "avatar.setAvatar",
                    },
                    netConst_TM = {
                        CS_BAG_USE_ITEM = "tmExchange.useItemInBag",
                        SC_HERO_TITLE_ACHIEVEMENT_CHG = "re.tmHeroTitle.getNewHeroTitle",
                        SC_USER_UPDATEUSER = "tmUser.updateUser",
                    },
                    noteConst = {
                        BAG_CHOOSECELLCALL = "bag.chooseItem",
                        NOTE_HEROSKIN_BAG_SELECT = "heroskin.bag_select",
                        NOTE_HEROSKIN_STAR_UP_SECCESS = "heroskin.star_up",
                        NOTE_FASHION_CHANGE = "fashion.change",
                        PLAYER_TITLE_REDP_CHG = "title.redp",
                        PLAYER_TITLE_TITLE_DATA_CHG = "title.chg",
                        USER_DATA_CHANGE = "user.chg",
                        USER_HEADFRAME_CHANGE = "user.headFrameChange",
                        NOTE_CLOSE_GAIN_PANEL = "gain.close",
                    },
                    noteConst_TM = {
                        BAG_CHOOSECELLCALL = "tm_bag.chooseItem",
                        NOTE_HEROSKIN_BAG_SELECT = "tm_heroskin.bag_select",
                        NOTE_FASHION_CHANGE = "tm_fashion.change",
                        PLAYER_TITLE_REDP_CHG = "tm_title.redp",
                        PLAYER_TITLE_TITLE_DATA_CHG = "tm_title.chg",
                        USER_DATA_CHANGE = "tm_user.chg",
                        NOTE_CLOSE_GAIN_PANEL = "tm_gain.close",
                    },
                    panelNameConst = {
                        bagItemChoosePanel = "bagItemChoosePanel",
                        gainItemListInfoPanel = "gainItemListInfoPanel",
                        gainItemListInfoSpecialPanel = "gainItemListInfoSpecialPanel",
                        heroTitleGetPanel = "heroTitleGetPanel",
                        spendGoldPanel = "spendGoldPanel",
                    },
                    panelNameConst_TM = {
                        bagItemChoosePanel = "tm_bagItemChoosePanel",
                        gainItemListInfoPanel = "tm_gainItemListInfoPanel",
                        gainItemListInfoSpecialPanel = "tm_gainItemListInfoSpecialPanel",
                        heroTitleGetPanel = "tm_heroTitleGetPanel",
                        spendGoldPanel = "tm_spendGoldPanel",
                    },
                }
)LUA") + std::string(R"LUA(
                _G.g.databaseManager = {
                    fashionReader = makeReader(mainFashions),
                    heroDressReader = makeReader(mainHeroDresses),
                    heroDressBookReader = makeReader({}),
                    heroStoryDressBookReader = makeReader({}),
                    heroTitleReader = makeReader(heroTitles),
                    playerTitleReader = makeReader({}),
                    headFrameReader = makeReader(headFrames),
                    priceIconReader = makeReader({ [1] = { id = 1, name = "Bạc", quality = 1 }, [36] = { id = 36, name = "Điển Tàng" }, [52] = { id = 52, name = "Danh Hiệu" }, [98] = { id = 98, name = "Trân Phẩm" } }),
                    specialReader = makeReader({ [4] = { id = 4, id_array = { 50, 79, 90, 103, 112, 139, 147 } } }),
                    heroSkinConfigReader = makeReader({ [1] = { id = 1, open_func = 1, item_order = {} } }),
                    currentConfigReader = { getBoxEvaluate = function() return {} end },
                }
                setmetatable(_G.g.util, { __index = require("utils.Util") })
                local wrapFn = assert(require("game.game_TM.manager_TM.DatabaseManager")._wrapCrossRealmReader, "_wrapCrossRealmReader must exist in TM DatabaseManager")
                _G.g.databaseManager_TM = {
                    fashionReader = makeReader(tmFashions),
                    heroDressReader = makeReader(tmHeroDresses),
                    heroDressBookReader = makeReader({}),
                    heroStoryDressBookReader = makeReader({}),
                    heroTitleReader = makeReader(heroTitles),
                    playerTitleReader = makeReader({}),
                    priceIconReader = _G.g.databaseManager.priceIconReader,
                }
                _G.g.databaseManager_TM.fashionReader = wrapFn(_G.g.databaseManager_TM.fashionReader, "fashionReader")
                _G.g.databaseManager_TM.heroDressReader = wrapFn(_G.g.databaseManager_TM.heroDressReader, "heroDressReader")
                _G.g.databaseManager_TM.heroTitleReader = wrapFn(_G.g.databaseManager_TM.heroTitleReader, "heroTitleReader")

                assert(_G.g.databaseManager_TM.fashionReader:getRowById(112) ~= nil, "TM fashionReader must fallback to Mainline for id=112")
                assert(_G.g.databaseManager_TM.heroDressReader:getRowById(147) ~= nil, "TM heroDressReader must fallback to Mainline for id=147")

                local netMain = makeNet(false)
                local netTm = makeNet(true)
                _G.g.network = netMain
                _G.g.network_TM = netTm

                local TMContext = require("core.TMContext")
                TMContext.installAllAliases()
                local PriceIconFactory = require("ui.PriceIconFactory")
                local PriceIconFactory_TM = require("game.game_TM.ui_TM.PriceIconFactory")
                _G.g.priceIconFactory = PriceIconFactory:ins()
                _G.g.priceIconFactory_TM = PriceIconFactory_TM:ins()
                _G.g.itemFactory = { getItemTypeByTid = function() return 2 end, getRecord = function(_, id) return { id = id, name = "Item_" .. tostring(id), quality = 8 } end }
                _G.g.itemFactory_TM = _G.g.itemFactory

                _G.g.mainData = {
                    userdata = {
                        level = 95,
                        sex = nil,
                        dress_info = {},
                        dress_new = {},
                        va_avatar = {},
                        avatar_id = 0,
                        addGoldRecharge = function() end,
                    },
                    openSwitchData = { isAlreadyOpen = function() return true end },
                    heroFormationData = { rpNode_arm = { clearState = function() end }, updateState = function() end },
                    fashionData = { setCalculateFlag = function() end, showAddAttr = function() end },
                    bagData = { daily_use = {}, bagIsFullByBagTb = function() return false end },
                }
                _G.g.mainData_TM = {
                    userdata = {
                        level = 95,
                        sex = nil,
                        dress_info = {},
                        dress_new = {},
                        va_avatar = {},
                        avatar_id = 0,
                        addGoldRecharge = function() end,
                    },
                    openSwitchData = { isAlreadyOpen = function() return true end },
                    heroFormationData = { rpNode_arm = { clearState = function() end }, updateState = function() end },
                    fashionData = { setCalculateFlag = function() end, showAddAttr = function() end },
                    bagData = { daily_use = {}, bagIsFullByBagTb = function() return false end },
                }

                local UserDataMain = require("game.gamedata.UserData")
                UserDataMain.regDressAddDress(_G.g.mainData.userdata)
                netMain:regPushCallback("user.updateUser", function(ret)
                    if ret and ret.va_avatar then _G.g.mainData.userdata.va_avatar = toarray(ret.va_avatar) end
                    if ret and ret.avatar_id then _G.g.mainData.userdata.avatar_id = tonumber(ret.avatar_id) end
                end)

                local UserDataTM = require("game.game_TM.gamedata_TM.UserData")
                UserDataTM.regDressAddDress(_G.g.mainData_TM.userdata)

                _G.g.mainData.heroDressData = require("game.gamedata.HeroDressData"):new()
                _G.g.mainData.heroSkinData = require("game.gamedata.HeroSkinData"):new()
                _G.g.mainData.heroTitleData = require("game.gamedata.HeroTitleData"):new()

                _G.g.mainData_TM.heroDressData = require("game.game_TM.gamedata_TM.HeroDressData"):new()
                _G.g.mainData_TM.heroSkinData = require("game.game_TM.gamedata_TM.HeroSkinData"):new()
                _G.g.mainData_TM.heroTitleData = require("game.game_TM.gamedata_TM.HeroTitleData"):new()
)LUA") + std::string(R"LUA(
                local HeadFrameNode = require("game.modules.headFrame.item.HeadFrameNode")
                local hfn = HeadFrameNode:new()
                hfn:setData(1, priceTypeConst.TYPE_5, true)
                hfn:showName(true)

                local mainBagInfo = nil
                netMain:sendMsg("bag.bagInfo", function(r) mainBagInfo = r end, {})
                local function findGidByTid(bagTbl, tid)
                    for _, sub in pairs(bagTbl.grid_info or bagTbl or {}) do
                        if type(sub) == "table" then
                            for gidStr, item in pairs(sub) do
                                if type(item) == "table" and tonumber(item.item_template_id) == tid then
                                    return tonumber(item.gid) or tonumber(gidStr)
                                end
                            end
                        end
                    end
                    error("missing tid=" .. tostring(tid) .. " in live bagInfo")
                end

                local mainHeroes = nil
                netMain:sendMsg("hero.getAllHeroes", function(r) mainHeroes = r end, {})
                local companionHid = nil
                local fallbackHid = nil
                for _, h in pairs(mainHeroes or {}) do
                    if type(h) == "table" and tonumber(h.hid) then
                        fallbackHid = tonumber(h.hid)
                        if (tonumber(h.htid) or 0) < 20000 then
                            companionHid = tonumber(h.hid)
                            break
                        end
                    end
                end
                companionHid = companionHid or fallbackHid
                assert(companionHid and companionHid > 0, "companion hero must exist")

                local BagItemChoosePanel = require("game.modules.bag.components.bagItemChoose.BagItemChoosePanel")
                local BagItemProxy = require("game.modules.bag.bagItem.BagItemProxy"):ins()
                local SAll = require("packs.init").S
                local mainBagPanelMock = { proxy = BagItemProxy }
                regNotification(_G.g.noteConst.BAG_CHOOSECELLCALL, SAll[4801], mainBagPanelMock)

                local function openChooseChestUI(panelCls, tid, bagTbl, chooseList)
                    local gid = findGidByTid(bagTbl, tid)
                    local pnl = panelCls:new(nil, { data = chooseList, id = gid, num = 1 })
                    local firstCell = pnl._listViewAdapter._cells[1]
                    assert(firstCell ~= nil, "BagChooseCell #1 must render")
                    firstCell:selected(nil, TOUCH_EVENT_ENDED)
                    pnl:chooseItem()
                end

                openChooseChestUI(BagItemChoosePanel, 20066, mainBagInfo, { {26, 90, 1} })
                openChooseChestUI(BagItemChoosePanel, 28937, mainBagInfo, { {26, 20, 1} })
                BagItemProxy:useGoods(findGidByTid(mainBagInfo, 28689), 1, {})
                openChooseChestUI(BagItemChoosePanel, 20070, mainBagInfo, { {36, 103, 1} })
                openChooseChestUI(BagItemChoosePanel, 20491, mainBagInfo, { {98, 139, 1} })
                openChooseChestUI(BagItemChoosePanel, 20491, mainBagInfo, { {98, 139, 1} })
                openChooseChestUI(BagItemChoosePanel, 20087, mainBagInfo, { {52, 1, 1} })
                openChooseChestUI(BagItemChoosePanel, 29000, mainBagInfo, { {35, 1, 1} })

                local GainSpecialMain = require("game.modules.uiModule.GainItemListInfoSpecialPanel")
                GainSpecialMain:new(nil, { id = 4, items = { {26, 90, 1}, {36, 103, 1}, {98, 139, 1}, {35, 1, 1} } })

                local mainFashionCnt = 0
                for _, v in pairs(_G.g.mainData.userdata.dress_info) do if v == 1 then mainFashionCnt = mainFashionCnt + 1 end end
                assert(mainFashionCnt >= 3, "Mainline dress_info must unlock >=3 fashions via live re.dress.addDress")
                local unlockedHdId = next(_G.g.mainData.heroDressData.dressMap)
                assert(unlockedHdId ~= nil, "Mainline heroDressData.dressMap must unlock via live re.dresshero.addDress")
                local unlockedSkin = nil
                for _, sk in pairs(_G.g.mainData.heroSkinData:getSkins()) do
                    if sk.isActivate == true then unlockedSkin = sk; break end
                end
                assert(unlockedSkin ~= nil, "Mainline Trân Phẩm skin must activate via live re.heroSkin.addSkin")
                assert((tonumber(unlockedSkin.star_materials) or 0) >= 1, "Second Trân Phẩm chest must grant star_materials>=1")
                assert(#(_G.g.mainData.userdata.va_avatar or {}) >= 1, "Mainline HeadFrame 29000 must update va_avatar via live user.updateUser")

                local hdRet = nil
                netMain:sendMsg("dressHero.setDress", function(r) hdRet = r end, { companionHid, unlockedHdId })
                assert(hdRet == "ok", "dressHero.setDress must return 'ok'")
                local skSetRet = nil
                netMain:sendMsg("heroSkin.setHeroSkin", function(r) skSetRet = r end, { companionHid, unlockedSkin.id, 2 })
                assert(skSetRet == "ok", "heroSkin.setHeroSkin must return 'ok'")

                TMContext.enter()
                local tmBagInfo = nil
                netTm:sendMsg("tmBag.bagInfo", function(r) tmBagInfo = r end, {})

                local TmBagItemCell = require("game.game_TM.modules_TM.bag.bagItem.BagItemCell")
                local TmBagItemProxy = require("game.game_TM.modules_TM.bag.bagItem.BagItemProxy"):ins()
                assert(TmBagItemCell.BagItemProxy == require("game.game_TM.modules_TM.bag.bagItem.BagItemProxy"), "TM BagItemCell must bind TM BagItemProxy (gp=true)")

                local TmBagItemChoosePanel = require("game.game_TM.modules_TM.bag.components.bagItemChoose.BagItemChoosePanel")
                local tmBagPanelMock = { proxy = TmBagItemProxy }
                regNotification(_G.g.noteConst_TM.BAG_CHOOSECELLCALL, SAll[4801], tmBagPanelMock)

                openChooseChestUI(TmBagItemChoosePanel, 28722, tmBagInfo, { {26, 50, 1} })
                openChooseChestUI(TmBagItemChoosePanel, 28929, tmBagInfo, { {26, 79, 1} })
                openChooseChestUI(TmBagItemChoosePanel, 20539, tmBagInfo, { {26, 112, 1} })
                openChooseChestUI(TmBagItemChoosePanel, 20413, tmBagInfo, { {36, 103, 1} })
                openChooseChestUI(TmBagItemChoosePanel, 20554, tmBagInfo, { {98, 147, 1} })

                local GainSpecialTM = require("game.game_TM.modules_TM.uiModule.GainItemListInfoSpecialPanel")
                GainSpecialTM:new(nil, { id = 4, items = { {26, 112, 1}, {36, 103, 1}, {98, 147, 1} } })

                local tmFashionCnt = 0
                local anyTmFid = nil
                for fid, v in pairs(_G.g.mainData_TM.userdata.dress_info) do
                    if v == 1 then tmFashionCnt = tmFashionCnt + 1; anyTmFid = tonumber(fid) end
                end
                assert(tmFashionCnt >= 3 and _G.g.mainData_TM.userdata.dress_info[112] == 1, "TM sk chests 28722/28929/20539 must unlock >=3 fashions including cross-realm 112")
                assert(next(_G.g.mainData_TM.heroDressData.dressMap) ~= nil, "TM sk chest 20413 must unlock heroDress via re.tmDresshero.addDress")
                local tmUnlockedSkin = nil
                for _, sk in pairs(_G.g.mainData_TM.heroSkinData:getSkins()) do
                    if sk.isActivate == true then tmUnlockedSkin = sk; break end
                end
                assert(tmUnlockedSkin ~= nil, "TM chest 20554 must unlock cross-realm Trân Phẩm skin via re.tmHeroSkin.addSkin")

                local tmSetRet = nil
                netTm:sendMsg("tmDress.set", function(r) tmSetRet = r end, { anyTmFid })
                assert(tmSetRet == true or tmSetRet == "ok", "tmDress.set must succeed")
                TMContext.exit()
            )LUA");

        lua_getglobal(L, "debug");
        lua_getfield(L, -1, "traceback");
        lua_remove(L, -2);
        if (luaL_loadstring(L, luaScript.c_str()) != 0 || lua_pcall(L, 0, 0, -2) != 0) {
            const std::string err = lua_tostring(L, -1) ? lua_tostring(L, -1) : "unknown lua error";
            lua_close(L);
            std::fprintf(stderr, "CrossRepo_21 Lua error: %s\n", err.c_str());
            REQUIRE_TRUE(false);
        }
        lua_close(L);

        REQUIRE_TRUE(bctx.mainRpcs >= 10);
        REQUIRE_TRUE(bctx.tmRpcs >= 6);
        REQUIRE_TRUE(bctx.pushesDelivered >= 15);

        liveTm.disconnect();
        liveMain.disconnect();
        return true;
    });
#endif

    clientA.disconnect();
    clientB.disconnect();
    gclient::net::CNetwork::destroySharedNetwork();
    return suite.finishCompact();
}
