#pragma once

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <list>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

namespace gclient::perf {

enum class WindowPowerState : uint8_t {
    Focused   = 0,
    Unfocused = 1,
    Minimized = 2
};

inline constexpr float       kDefaultForegroundAnimationInterval = 1.0f / 60.0f;
inline constexpr float       kUnfocusedAnimationInterval         = 1.0f / 15.0f;
inline constexpr float       kMinimizedAnimationInterval         = 1.0f / 4.0f;
inline constexpr float       kTurboAnimationInterval             = 0.0f;
inline constexpr float       kMinAnimationInterval               = 1.0f / 240.0f;
inline constexpr float       kMaxAnimationInterval               = 1.0f;
inline constexpr int         kDefaultMaxBackbufferHeight         = 1080;
inline constexpr std::size_t kDefaultMaxUnusedSpineEntries       = 24u;
inline constexpr int         kMinOpaqueJpgRgb565Width            = 512;
inline constexpr int         kMinOpaqueJpgRgb565Height           = 256;

[[nodiscard]] inline float sanitizeAnimationInterval(float rawInterval) noexcept {
    if (!std::isfinite(rawInterval) || rawInterval <= 0.0f) {
        return kDefaultForegroundAnimationInterval;
    }
    return std::clamp(rawInterval, kMinAnimationInterval, kMaxAnimationInterval);
}

[[nodiscard]] inline WindowPowerState resolveWindowPowerState(bool focused, bool minimized) noexcept {
    if (minimized) return WindowPowerState::Minimized;
    return focused ? WindowPowerState::Focused : WindowPowerState::Unfocused;
}

struct TurboWindowPolicy {
    bool hiddenWindow = false;
    bool noRender     = false;
    bool vsync        = true;
    bool muteAudio    = false;
};

[[nodiscard]] inline TurboWindowPolicy resolveTurboWindowPolicy(bool turboTest,
                                                                int hiddenOverride,
                                                                int noRenderOverride,
                                                                bool muteAudio) noexcept {
    TurboWindowPolicy out{};
    out.hiddenWindow = (hiddenOverride >= 0) ? (hiddenOverride != 0) : turboTest;
    out.noRender     = (noRenderOverride >= 0) ? (noRenderOverride != 0) : turboTest;
    out.vsync        = !turboTest;
    out.muteAudio    = muteAudio || turboTest;
    return out;
}

[[nodiscard]] inline float computeEffectiveAnimationInterval(float foregroundInterval,
                                                             WindowPowerState state,
                                                             bool turboTest = false) noexcept {
    if (turboTest) return kTurboAnimationInterval;
    const float fg = sanitizeAnimationInterval(foregroundInterval);
    switch (state) {
        case WindowPowerState::Focused:
            return fg;
        case WindowPowerState::Unfocused:
            return (std::max)(fg, kUnfocusedAnimationInterval);
        case WindowPowerState::Minimized:
            return (std::max)(fg, kMinimizedAnimationInterval);
    }
    return fg;
}

[[nodiscard]] inline std::pair<int, int> computeCappedBackbufferSize(int rawWidth,
                                                                     int rawHeight,
                                                                     int maxHeight) noexcept {
    if (maxHeight <= 0 || rawWidth <= 0 || rawHeight <= 0 || rawHeight <= maxHeight) {
        return {rawWidth, rawHeight};
    }
    const double scale = static_cast<double>(maxHeight) / static_cast<double>(rawHeight);
    const int cappedW = (std::max)(1, static_cast<int>(std::lround(static_cast<double>(rawWidth) * scale)));
    return {cappedW, maxHeight};
}

[[nodiscard]] inline bool isOpaqueJpgPath(std::string_view path) noexcept {
    auto asciiLower = [](char c) noexcept -> char {
        return (c >= 'A' && c <= 'Z') ? static_cast<char>(c - 'A' + 'a') : c;
    };
    auto endsWithCI = [&](std::string_view suffix) noexcept -> bool {
        if (path.size() < suffix.size()) return false;
        const size_t offset = path.size() - suffix.size();
        for (size_t i = 0; i < suffix.size(); ++i) {
            if (asciiLower(path[offset + i]) != suffix[i]) return false;
        }
        return true;
    };
    return endsWithCI(".jpg") || endsWithCI(".jpeg");
}

[[nodiscard]] inline bool shouldUseRgb565ForOpaqueJpg(std::string_view path,
                                                      int width,
                                                      int height,
                                                      bool hasAlpha,
                                                      bool featureEnabled = true) noexcept {
    if (!featureEnabled || hasAlpha) return false;
    if (width < kMinOpaqueJpgRgb565Width || height < kMinOpaqueJpgRgb565Height) return false;
    return isOpaqueJpgPath(path);
}

// Bounded LRU cache that evicts only unused entries (shared_ptr::use_count() <= 1).
// Active entries referenced by live objects (use_count() > 1) are never evicted during gameplay.
template <typename T>
class UnusedBoundedLruCache {
public:
    explicit UnusedBoundedLruCache(std::size_t maxUnused = kDefaultMaxUnusedSpineEntries) noexcept
        : m_maxUnused(maxUnused) {}

    [[nodiscard]] std::size_t maxUnused() const noexcept { return m_maxUnused; }
    [[nodiscard]] std::size_t size() const noexcept { return m_lru.size(); }
    [[nodiscard]] bool empty() const noexcept { return m_lru.empty(); }

    [[nodiscard]] bool contains(const std::string& key) const {
        return m_index.find(key) != m_index.end();
    }

    [[nodiscard]] std::shared_ptr<T> find(const std::string& key) {
        auto it = m_index.find(key);
        if (it == m_index.end()) return {};
        m_lru.splice(m_lru.begin(), m_lru, it->second);
        return it->second->second;
    }

    void put(const std::string& key, std::shared_ptr<T> value) {
        std::shared_ptr<T> replaced;
        if (auto it = m_index.find(key); it != m_index.end()) {
            replaced = std::move(it->second->second);
            it->second->second = std::move(value);
            m_lru.splice(m_lru.begin(), m_lru, it->second);
        } else {
            m_lru.emplace_front(key, std::move(value));
            m_index.emplace(key, m_lru.begin());
        }
        replaced.reset();
        evictExcessUnused();
    }

    bool erase(const std::string& key) {
        auto it = m_index.find(key);
        if (it == m_index.end()) return false;
        std::shared_ptr<T> dropped = std::move(it->second->second);
        m_lru.erase(it->second);
        m_index.erase(it);
        dropped.reset();
        return true;
    }

    // Evicts every cached entry with no external references (use_count() <= 1).
    // Returns the number of entries evicted.
    std::size_t purgeUnused() {
        std::vector<std::shared_ptr<T>> evicted;
        for (auto it = m_lru.begin(); it != m_lru.end();) {
            if (!it->second || it->second.use_count() <= 1) {
                evicted.push_back(std::move(it->second));
                m_index.erase(it->first);
                it = m_lru.erase(it);
            } else {
                ++it;
            }
        }
        const std::size_t count = evicted.size();
        evicted.clear();
        return count;
    }

    // Clears every entry regardless of external reference count (shutdown / soft-restart only).
    void clearAll() {
        std::vector<std::shared_ptr<T>> evicted;
        evicted.reserve(m_lru.size());
        for (auto& kv : m_lru) evicted.push_back(std::move(kv.second));
        m_index.clear();
        m_lru.clear();
        evicted.clear();
    }

    std::size_t evictExcessUnused() {
        std::size_t unusedCount = 0;
        for (const auto& kv : m_lru) {
            if (!kv.second || kv.second.use_count() <= 1) ++unusedCount;
        }
        if (unusedCount <= m_maxUnused) return 0;

        std::vector<std::shared_ptr<T>> evicted;
        evicted.reserve(unusedCount - m_maxUnused);
        for (auto it = m_lru.end(); it != m_lru.begin() && unusedCount > m_maxUnused;) {
            --it;
            if (!it->second || it->second.use_count() <= 1) {
                evicted.push_back(std::move(it->second));
                m_index.erase(it->first);
                it = m_lru.erase(it);
                --unusedCount;
            }
        }
        const std::size_t count = evicted.size();
        evicted.clear();
        return count;
    }

    [[nodiscard]] std::size_t unusedCount() const noexcept {
        std::size_t count = 0;
        for (const auto& kv : m_lru) {
            if (!kv.second || kv.second.use_count() <= 1) ++count;
        }
        return count;
    }

private:
    using LruList = std::list<std::pair<std::string, std::shared_ptr<T>>>;
    std::size_t                                               m_maxUnused;
    LruList                                                   m_lru;
    std::unordered_map<std::string, typename LruList::iterator> m_index;
};

} // namespace gclient::perf
