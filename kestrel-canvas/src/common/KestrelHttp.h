#pragma once
// Header-only C++20 libcurl initialization/TLS helper, dead-staging endpoint rewriter, and thread-safe MainThreadEventQueue<T>.

#include "common/KestrelBinaryReader.h"
#include "common/KestrelUtf8.h"

#include <array>
#include <filesystem>
#include <mutex>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#if __has_include(<curl/curl.h>)
#include <curl/curl.h>
#define GCLIENT_HTTP_HAS_CURL 1
#else
#define GCLIENT_HTTP_HAS_CURL 0
#endif

namespace gclient::http {

template <typename Event>
class MainThreadEventQueue {
public:
    void push(Event ev) {
        std::lock_guard<std::mutex> lk(mu_);
        items_.push_back(std::move(ev));
    }

    void drain(std::vector<Event>& out) {
        std::lock_guard<std::mutex> lk(mu_);
        if (items_.empty()) return;
        if (out.empty()) {
            out.swap(items_);
        } else {
            out.insert(out.end(), std::make_move_iterator(items_.begin()), std::make_move_iterator(items_.end()));
            items_.clear();
        }
    }

    template <typename Fn>
    size_t drainForEach(Fn&& fn) {
        std::vector<Event> batch;
        drain(batch);
        for (auto& ev : batch) fn(std::move(ev));
        return batch.size();
    }

    void clear() {
        std::lock_guard<std::mutex> lk(mu_);
        items_.clear();
    }

    bool empty() const {
        std::lock_guard<std::mutex> lk(mu_);
        return items_.empty();
    }

private:
    mutable std::mutex mu_;
    std::vector<Event> items_;
};

struct EndpointRewritePolicy {
    static constexpr std::array<std::string_view, 8> kLegacyStagingHosts = {
        "mapi.omg3q.zing.vn", "login.omg3q.zing.vn", "dir.omg3q.zing.vn", "update.omg3q.zing.vn",
        "cdn.omg3q.zing.vn",  "192.168.1.240",       "10.0.0.240",        "staging.babeltime.com"
    };

    static constexpr std::array<std::string_view, 5> kDeadVendorDomains = {
        "zing.vn", "zingplay.com", "vnggames.com", "gtarcade.com", "babeltime.com"
    };

    static inline bool isLegacyDeadHost(std::string_view host) noexcept {
        for (auto h : kLegacyStagingHosts) {
            if (gclient::common::equalsAsciiCI(host, h)) return true;
        }
        return gclient::common::endsWithAsciiCI(host, ".omg3q.zing.vn");
    }

    static inline bool isDeadStagingDomainOrHost(std::string_view host) noexcept {
        if (host.empty()) return false;
        if (isLegacyDeadHost(host)) return true;
        for (std::string_view dom : kDeadVendorDomains) {
            if (gclient::common::equalsAsciiCI(host, dom)) return true;
            if (host.size() > dom.size() && host[host.size() - dom.size() - 1] == '.' &&
                gclient::common::endsWithAsciiCI(host, dom)) {
                return true;
            }
        }
        return false;
    }

    static inline std::string extractUrlHost(std::string_view url, size_t* hostStart = nullptr, size_t* hostEnd = nullptr) {
        const size_t p = url.find("://");
        const size_t s = (p == std::string_view::npos) ? 0 : (p + 3);
        const size_t slash = url.find_first_of("/?#", s);
        const size_t end = (slash == std::string_view::npos) ? url.size() : slash;
        std::string_view authority = url.substr(s, end - s);
        if (const size_t at = authority.rfind('@'); at != std::string_view::npos) {
            authority.remove_prefix(at + 1);
        }
        const size_t colon = authority.find(':');
        if (hostStart) *hostStart = s;
        if (hostEnd) *hostEnd = end;
        return gclient::common::toLowerAscii(colon == std::string_view::npos ? authority : authority.substr(0, colon));
    }

    static inline std::string rewriteToBase(std::string_view url, std::string_view overrideBase) {
        if (overrideBase.empty() || url.empty()) return std::string(url);
        size_t hs = 0, he = 0;
        if (!isLegacyDeadHost(extractUrlHost(url, &hs, &he))) return std::string(url);
        const std::string_view base = gclient::common::stripTrailingSlashes(gclient::common::trimAscii(overrideBase));
        return std::string(base) + std::string(url.substr(he));
    }
};

#if GCLIENT_HTTP_HAS_CURL
inline void ensureCurlGlobalInit() {
    static std::once_flag s_once;
    std::call_once(s_once, []() { curl_global_init(CURL_GLOBAL_DEFAULT); });
}

inline void configureCurlTlsAndTimeouts(
    CURL* curl,
    long connectTimeoutMs = 5000,
    long totalTimeoutMs = 15000,
    bool verifyPeer = true,
    const std::string& caBundle = {})
{
    if (!curl) return;
    curl_easy_setopt(curl, CURLOPT_NOSIGNAL, 1L);
    curl_easy_setopt(curl, CURLOPT_FOLLOWLOCATION, 1L);
    curl_easy_setopt(curl, CURLOPT_MAXREDIRS, 5L);
    curl_easy_setopt(curl, CURLOPT_CONNECTTIMEOUT_MS, connectTimeoutMs);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT_MS, totalTimeoutMs);
#ifdef CURLSSLOPT_NATIVE_CA
    curl_easy_setopt(curl, CURLOPT_SSL_OPTIONS, static_cast<long>(CURLSSLOPT_NATIVE_CA));
#endif
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYPEER, verifyPeer ? 1L : 0L);
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYHOST, verifyPeer ? 2L : 0L);
    if (verifyPeer && !caBundle.empty()) curl_easy_setopt(curl, CURLOPT_CAINFO, caBundle.c_str());
}

struct SimpleHttpResponse {
    long statusCode = 0;
    std::string body;
    std::string headers;
    std::string error;
    bool ok() const noexcept { return error.empty() && statusCode >= 200 && statusCode < 300; }
};

namespace detail {
inline size_t appendWriteCb(char* ptr, size_t size, size_t nmemb, void* userdata) {
    const size_t total = size * nmemb;
    if (userdata && ptr && total > 0) static_cast<std::string*>(userdata)->append(ptr, total);
    return total;
}

inline std::mutex& cookieShareMutexFor(curl_lock_data data) {
    // Heap-allocated immortal array so detached worker threads racing process exit never hit destroyed static mutexes.
    static auto* s_mtxs = new std::array<std::mutex, CURL_LOCK_DATA_LAST + 1>();
    const size_t idx = (data >= 0 && static_cast<size_t>(data) < s_mtxs->size()) ? static_cast<size_t>(data) : 0u;
    return (*s_mtxs)[idx];
}

inline void curlShareLockCb(CURL*, curl_lock_data data, curl_lock_access, void*) { cookieShareMutexFor(data).lock(); }
inline void curlShareUnlockCb(CURL*, curl_lock_data data, void*) { cookieShareMutexFor(data).unlock(); }
} // namespace detail

inline CURLSH* sharedCookieJarHandle() {
    ensureCurlGlobalInit();
    static CURLSH* s_share = []() -> CURLSH* {
        CURLSH* sh = curl_share_init();
        if (sh) {
            curl_share_setopt(sh, CURLSHOPT_LOCKFUNC, &detail::curlShareLockCb);
            curl_share_setopt(sh, CURLSHOPT_UNLOCKFUNC, &detail::curlShareUnlockCb);
            curl_share_setopt(sh, CURLSHOPT_SHARE, CURL_LOCK_DATA_COOKIE);
        }
        return sh;
    }();
    return s_share;
}

inline void clearSharedCookies() {
    ensureCurlGlobalInit();
    if (CURL* c = curl_easy_init()) {
        if (CURLSH* sh = sharedCookieJarHandle()) curl_easy_setopt(c, CURLOPT_SHARE, sh);
        curl_easy_setopt(c, CURLOPT_COOKIELIST, "ALL");
        curl_easy_cleanup(c);
    }
}

inline void attachSharedCookieEngine(CURL* curl, const std::string& cookieJarPath = {}) {
    if (!curl) return;
    if (CURLSH* sh = sharedCookieJarHandle()) curl_easy_setopt(curl, CURLOPT_SHARE, sh);
    if (!cookieJarPath.empty()) {
        std::error_code ec;
        const auto parent = gclient::utf8::utf8ToFsPath(cookieJarPath).parent_path();
        if (!parent.empty()) std::filesystem::create_directories(parent, ec);
        curl_easy_setopt(curl, CURLOPT_COOKIEFILE, cookieJarPath.c_str());
        curl_easy_setopt(curl, CURLOPT_COOKIEJAR, cookieJarPath.c_str());
    } else {
        curl_easy_setopt(curl, CURLOPT_COOKIEFILE, "");
    }
}

inline SimpleHttpResponse performCurlRequest(
    const std::string& url,
    const std::string* postBody = nullptr,
    const std::string& cookieJarPath = {},
    long connectTimeoutMs = 5000,
    long totalTimeoutMs = 15000,
    bool verifyPeer = true,
    const std::string& caBundle = {})
{
    ensureCurlGlobalInit();
    SimpleHttpResponse res;
    CURL* curl = curl_easy_init();
    if (!curl) { res.error = "curl_easy_init failed"; return res; }
    configureCurlTlsAndTimeouts(curl, connectTimeoutMs, totalTimeoutMs, verifyPeer, caBundle);
    curl_easy_setopt(curl, CURLOPT_URL, url.c_str());
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, &detail::appendWriteCb);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &res.body);
    curl_easy_setopt(curl, CURLOPT_HEADERFUNCTION, &detail::appendWriteCb);
    curl_easy_setopt(curl, CURLOPT_HEADERDATA, &res.headers);
    attachSharedCookieEngine(curl, cookieJarPath);
    if (postBody) {
        curl_easy_setopt(curl, CURLOPT_POST, 1L);
        curl_easy_setopt(curl, CURLOPT_POSTFIELDS, postBody->data());
        curl_easy_setopt(curl, CURLOPT_POSTFIELDSIZE, static_cast<long>(postBody->size()));
    }
    const CURLcode code = curl_easy_perform(curl);
    if (code != CURLE_OK) res.error = curl_easy_strerror(code);
    else curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &res.statusCode);
    curl_easy_cleanup(curl);
    return res;
}
#endif

} // namespace gclient::http
