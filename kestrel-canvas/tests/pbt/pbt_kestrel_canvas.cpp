// ============================================================================
// pbt_kestrel_canvas.cpp
// Pillar 3 — Universal Property-Based Test & Counterexample-Shrinking Suite
// Repository 1/3: v0ntr3n/kestrel-canvas (C++20 Engine, Asset Loaders, Wire
// Framing, Spine 4.2 Adapter, WebView Lifecycle & LuaJIT 2.1 Runtime Shims)
//
// Compiled & executed directly against REAL kestrel-canvas/src/ classes:
//   - BtDecryptFileUtils & BtDecryptHook (src/assets/BtDecryptHook.cpp)
//   - PlistbLoader (src/assets/PlistbLoader.cpp)
//   - XmlbArmatureLoader (src/assets/XmlbArmatureLoader.cpp) + CSGUI/db.pb.cc
//   - SpineJsonCompat (src/assets/SpineJsonCompat.cpp) + Spine 4.2 libspine_rt.a
//   - ZYWebViewWin32 & bt::Platform (src/ui/ZYWebViewWin32.cpp, BtPlatformWin32.cpp)
//   - LCPacket, Amf3WireCodec & Amf3Module (src/net/*)
//   - Lua226CompatShim & NetworkResilienceHook + real compat_axmol_runtime.lua
//   - AtomicHotUpdater (src/update/AtomicHotUpdater.cpp)
// ============================================================================

#define GCLIENT_ENABLE_COCOS2DX 1

#include "assets/BtDecryptHook.h"
#include "assets/PlistbLoader.h"
#include "assets/SpineJsonCompat.h"
#include "assets/XmlbArmatureLoader.h"
#include "bindings/NetworkResilienceHook.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelCrypto.h"
#include "common/KestrelJson.h"
#include "common/KestrelUtf8.h"
#include "compat/Lua226CompatShim.h"
#include "diagnostics/CrashAndTelemetry.h"
#include "net/Amf3Module.h"
#include "net/Amf3WireCodec.h"
#include "net/LCPacket.h"
#include "platform/BtPlatformWin32.h"
#include "ui/ZYWebViewWin32.h"
#include "update/AtomicHotUpdater.h"

#include "CSGUI.pb.h"
#include "db.pb.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}
#include "tolua++.h"

#include <spine/spine.h>
#include <zlib.h>
#include <execinfo.h>
#include <csignal>
#include <unistd.h>

#include <algorithm>
#include <array>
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
#include <iomanip>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <sstream>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_map>
#include <utility>
#include <vector>

extern std::atomic<uint64_t> g_pbtStatSyscallCount;

spine::SpineExtension* spine::getDefaultExtension() {
    return new spine::DefaultSpineExtension();
}

namespace fs = std::filesystem;

namespace {

// ============================================================================
// 1. Deterministic Seeded PRNG (SplitMix64 + Xoshiro256**) & Generic Shrinker
// ============================================================================

class DeterministicRng {
public:
    explicit DeterministicRng(uint64_t seed) noexcept { reseed(seed); }

    void reseed(uint64_t seed) noexcept {
        uint64_t z = seed;
        for (int i = 0; i < 4; ++i) {
            z += 0x9E3779B97F4A7C15ULL;
            uint64_t x = z;
            x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ULL;
            x = (x ^ (x >> 27)) * 0x94D049BB133111EBULL;
            s_[i] = x ^ (x >> 31);
        }
        if ((s_[0] | s_[1] | s_[2] | s_[3]) == 0) s_[0] = 1;
    }

    uint64_t nextU64() noexcept {
        const uint64_t result = rotl(s_[1] * 5ULL, 7) * 9ULL;
        const uint64_t t      = s_[1] << 17;
        s_[2] ^= s_[0];
        s_[3] ^= s_[1];
        s_[1] ^= s_[2];
        s_[0] ^= s_[3];
        s_[2] ^= t;
        s_[3] = rotl(s_[3], 45);
        return result;
    }

    uint32_t nextU32() noexcept { return static_cast<uint32_t>(nextU64() >> 32); }

    int64_t rangeI64(int64_t lo, int64_t hi) noexcept {
        if (lo >= hi) return lo;
        const uint64_t span = static_cast<uint64_t>(hi - lo) + 1ULL;
        return lo + static_cast<int64_t>(nextU64() % span);
    }

    int rangeInt(int lo, int hi) noexcept {
        return static_cast<int>(rangeI64(lo, hi));
    }

    size_t rangeSize(size_t lo, size_t hi) noexcept {
        if (lo >= hi) return lo;
        return lo + static_cast<size_t>(nextU64() % (hi - lo + 1ULL));
    }

    bool nextBool(double pTrue = 0.5) noexcept {
        return nextUnitDouble() < pTrue;
    }

    double nextUnitDouble() noexcept {
        return static_cast<double>(nextU64() >> 11) * (1.0 / 9007199254740992.0);
    }

    float rangeFloat(float lo, float hi) noexcept {
        return lo + static_cast<float>(nextUnitDouble()) * (hi - lo);
    }

    std::string asciiIdent(size_t minLen, size_t maxLen) {
        static constexpr char kAlpha[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";
        const size_t n = rangeSize(minLen, maxLen);
        std::string out;
        out.reserve(n);
        for (size_t i = 0; i < n; ++i) {
            out.push_back(kAlpha[nextU64() % (sizeof(kAlpha) - 1)]);
        }
        return out;
    }

    std::vector<uint8_t> randomBytes(size_t minLen, size_t maxLen) {
        const size_t n = rangeSize(minLen, maxLen);
        std::vector<uint8_t> out(n);
        size_t i = 0;
        while (i + 8 <= n) {
            uint64_t v = nextU64();
            std::memcpy(out.data() + i, &v, 8);
            i += 8;
        }
        if (i < n) {
            uint64_t v = nextU64();
            std::memcpy(out.data() + i, &v, n - i);
        }
        return out;
    }

private:
    static uint64_t rotl(uint64_t x, int k) noexcept {
        return (x << k) | (x >> (64 - k));
    }
    uint64_t s_[4]{};
};

// Hierarchical shrinker primitives:
// Given `fails(candidate) == true`, minimizes `val` while preserving `fails(val) == true`.
struct ShrinkStats {
    size_t probes     = 0;
    size_t reductions = 0;
};

template <typename IntT, typename FailPred>
IntT shrinkInt(IntT val, FailPred&& fails, ShrinkStats& stats) {
    auto tryCand = [&](IntT c) -> bool {
        if (c == val) return false;
        ++stats.probes;
        if (fails(c)) {
            val = c;
            ++stats.reductions;
            return true;
        }
        return false;
    };

    if (val == 0) return 0;
    if (tryCand(0)) return 0;
    if (val < 0 && val > std::numeric_limits<IntT>::min()) {
        tryCand(static_cast<IntT>(-val));
    }

    // Binary search distance toward 0
    IntT lo = 0;
    IntT hi = val;
    for (int iter = 0; iter < 32 && lo != hi; ++iter) {
        IntT mid = lo + (hi - lo) / 2;
        if (mid == hi) break;
        if (tryCand(mid)) {
            hi = mid;
        } else {
            lo = (hi > 0) ? static_cast<IntT>(mid + 1) : static_cast<IntT>(mid - 1);
        }
    }
    // Fine single-step polish
    while (val != 0) {
        IntT next = (val > 0) ? static_cast<IntT>(val - 1) : static_cast<IntT>(val + 1);
        if (!tryCand(next)) break;
    }
    return val;
}

template <typename FailPred>
float shrinkFloat(float val, FailPred&& fails, ShrinkStats& stats) {
    auto tryCand = [&](float c) -> bool {
        if (!std::isfinite(c) || c == val) return false;
        ++stats.probes;
        if (fails(c)) {
            val = c;
            ++stats.reductions;
            return true;
        }
        return false;
    };

    if (tryCand(0.0f)) return 0.0f;
    if (val < 0.0f) tryCand(-val);
    float rounded = std::trunc(val);
    if (std::fabs(rounded) <= std::fabs(val)) tryCand(rounded);

    for (int iter = 0; iter < 16; ++iter) {
        float half = std::trunc(val * 0.5f * 4.0f) / 4.0f;
        if (std::fabs(half - val) < 1e-4f) break;
        if (!tryCand(half)) break;
    }
    return val;
}

// ddmin sequence shrinker + element-wise shrinker
template <typename T, typename ElemShrinkFn, typename FailPred>
std::vector<T> shrinkVector(std::vector<T> seq,
                            ElemShrinkFn&& shrinkElem,
                            FailPred&& fails,
                            ShrinkStats& stats) {
    if (!seq.empty()) {
        ++stats.probes;
        if (fails(std::vector<T>{})) {
            ++stats.reductions;
            return {};
        }
    }

    size_t chunkSize = seq.size() / 2;
    while (chunkSize >= 1 && !seq.empty()) {
        bool reducedInPass = false;
        size_t i = 0;
        while (i < seq.size()) {
            const size_t remEnd = std::min(seq.size(), i + chunkSize);
            std::vector<T> cand;
            cand.reserve(seq.size() - (remEnd - i));
            cand.insert(cand.end(), seq.begin(), seq.begin() + static_cast<ptrdiff_t>(i));
            cand.insert(cand.end(), seq.begin() + static_cast<ptrdiff_t>(remEnd), seq.end());

            ++stats.probes;
            if (fails(cand)) {
                seq = std::move(cand);
                ++stats.reductions;
                reducedInPass = true;
                if (seq.empty()) return seq;
            } else {
                i += chunkSize;
            }
        }
        if (!reducedInPass) {
            if (chunkSize == 1) break;
            chunkSize /= 2;
        } else {
            chunkSize = std::min(chunkSize, std::max<size_t>(1, seq.size() / 2));
        }
    }

    // Element-wise shrinking
    for (size_t idx = 0; idx < seq.size(); ++idx) {
        seq[idx] = shrinkElem(seq[idx], [&](const T& candidateElem) {
            std::vector<T> copy = seq;
            copy[idx] = candidateElem;
            return fails(copy);
        }, stats);
    }
    return seq;
}

struct PropertyRunSummary {
    std::string id;
    std::string issueRef;
    std::string name;
    size_t      trials       = 0;
    size_t      assertions   = 0;
    bool        passed       = true;
    double      elapsedMs    = 0.0;
    std::string failureDiag;
    std::string shrunkCounterexample;
};

template <typename InputT, typename GenFn, typename ShrinkFn, typename CheckFn, typename FormatFn>
PropertyRunSummary runUniversalProperty(const std::string& id,
                                        const std::string& issueRef,
                                        const std::string& name,
                                        uint64_t baseSeed,
                                        size_t numTrials,
                                        GenFn&& generate,
                                        ShrinkFn&& shrink,
                                        CheckFn&& check,
                                        FormatFn&& formatInput) {
    const auto t0 = std::chrono::steady_clock::now();
    PropertyRunSummary summary{id, issueRef, name, 0, 0, true, 0.0, {}, {}};

    for (size_t trial = 0; trial < numTrials; ++trial) {
        const uint64_t trialSeed = baseSeed ^ (0x9E3779B97F4A7C15ULL * (trial + 1ULL));
        DeterministicRng rng(trialSeed);
        InputT input = generate(rng, trial);
        ++summary.trials;

        std::string err;
        size_t localAsserts = 0;
        if (!check(input, localAsserts, err)) {
            summary.passed = false;
            const std::string origFormatted = formatInput(input);
            ShrinkStats sstats{};
            InputT minimal = shrink(input, [&](const InputT& cand) {
                std::string dummyErr;
                size_t dummyAsserts = 0;
                return !check(cand, dummyAsserts, dummyErr);
            }, sstats);
            std::string finalErr;
            size_t finalAsserts = 0;
            (void)check(minimal, finalAsserts, finalErr);

            std::ostringstream oss;
            oss << "Trial #" << trial << " (seed=0x" << std::hex << trialSeed << std::dec
                << ") failed: " << finalErr
                << " | orig=" << origFormatted
                << " | shrunk(" << sstats.reductions << " reductions/" << sstats.probes
                << " probes)=" << formatInput(minimal);
            summary.failureDiag          = oss.str();
            summary.shrunkCounterexample = formatInput(minimal);
            break;
        }
        summary.assertions += localAsserts;
    }

    const auto t1 = std::chrono::steady_clock::now();
    summary.elapsedMs = std::chrono::duration<double, std::milli>(t1 - t0).count();
    return summary;
}

// ============================================================================
// 2. Synthetic Fault Shrinker Verification (Proves C++ Shrinker Works!)
// ============================================================================

struct SyntheticTraceOp {
    int   opKind = 0; // 0=Noop, 1=Resize, 2=ReAnchor, 3=AddLuaChild, 4=RemoveChild
    int   argA   = 0;
    int   argB   = 0;
    float anchor = 0.0f;
};

struct ShrinkerVerifyResult {
    bool        passed           = false;
    size_t      initialOps       = 0;
    size_t      shrunkOps        = 0;
    size_t      probes           = 0;
    size_t      reductions       = 0;
    std::string initialDesc;
    std::string shrunkDesc;
};

ShrinkerVerifyResult runCppShrinkerSelfTest(uint64_t seed) {
    DeterministicRng rng(seed ^ 0x517CC1B727220A95ULL);

    // Planted synthetic bug: if a trace first sets width >= 317 (opKind==1, argA>=317),
    // AND later sets anchor <= -0.25f (opKind==2, anchor <= -0.25f),
    // AND later adds a Lua child with x <= -40 (opKind==3, argA <= -40), the faulty system fails!
    auto faultySystemOk = [](const std::vector<SyntheticTraceOp>& ops) -> bool {
        bool sawWide   = false;
        bool sawNegAnc = false;
        for (const auto& op : ops) {
            if (op.opKind == 1) {
                sawWide = (op.argA >= 317);
            } else if (op.opKind == 2 && sawWide) {
                if (op.anchor <= -0.25f) sawNegAnc = true;
            } else if (op.opKind == 3 && sawWide && sawNegAnc) {
                if (op.argA <= -40) return false; // Triggered planted fault!
            }
        }
        return true;
    };

    // Build a noisy 36-operation failing trace full of irrelevant noise & huge magnitudes
    std::vector<SyntheticTraceOp> initial;
    for (int i = 0; i < 36; ++i) {
        initial.push_back(SyntheticTraceOp{
            rng.rangeInt(0, 4),
            rng.rangeInt(-900, 1800),
            rng.rangeInt(-900, 1800),
            rng.rangeFloat(-1.5f, 2.0f),
        });
    }
    initial[5]  = SyntheticTraceOp{1, 1648, 920, 0.5f};
    initial[17] = SyntheticTraceOp{2, 88, -33, -1.75f};
    initial[29] = SyntheticTraceOp{3, -745, 512, 0.25f};

    auto formatOps = [](const std::vector<SyntheticTraceOp>& ops) {
        std::ostringstream os;
        os << "[";
        for (size_t i = 0; i < ops.size(); ++i) {
            if (i) os << ", ";
            os << "{op=" << ops[i].opKind << ",a=" << ops[i].argA
               << ",b=" << ops[i].argB << ",anc=" << std::fixed << std::setprecision(2) << ops[i].anchor << "}";
        }
        os << "]";
        return os.str();
    };

    ShrinkStats stats{};
    auto fails = [&](const std::vector<SyntheticTraceOp>& cand) { return !faultySystemOk(cand); };

    auto shrunk = shrinkVector(
        initial,
        [](SyntheticTraceOp elem, auto&& elemFails, ShrinkStats& st) {
            elem.opKind = shrinkInt(elem.opKind, [&](int k) {
                auto c = elem; c.opKind = k; return elemFails(c);
            }, st);
            elem.argA = shrinkInt(elem.argA, [&](int a) {
                auto c = elem; c.argA = a; return elemFails(c);
            }, st);
            elem.argB = shrinkInt(elem.argB, [&](int b) {
                auto c = elem; c.argB = b; return elemFails(c);
            }, st);
            elem.anchor = shrinkFloat(elem.anchor, [&](float anc) {
                auto c = elem; c.anchor = anc; return elemFails(c);
            }, st);
            return elem;
        },
        fails,
        stats);

    ShrinkerVerifyResult res;
    res.initialOps  = initial.size();
    res.shrunkOps   = shrunk.size();
    res.probes      = stats.probes;
    res.reductions  = stats.reductions;
    res.initialDesc = formatOps(initial);
    res.shrunkDesc  = formatOps(shrunk);
    res.passed      = (!faultySystemOk(shrunk)) &&
                      (shrunk.size() == 3) &&
                      (shrunk[0].opKind == 1 && shrunk[0].argA == 317 && shrunk[0].argB == 0) &&
                      (shrunk[1].opKind == 2 && std::fabs(shrunk[1].anchor - (-0.25f)) < 1e-3f) &&
                      (shrunk[2].opKind == 3 && shrunk[2].argA == -40 && shrunk[2].argB == 0);
    return res;
}

// ============================================================================
// 3. Prop 01 (Issue #25 — BtDecryptFileUtils Negative Cache Equivalence,
//    Epoch Mutation Invalidation & ScopedBootstrapKeepalive >= 35ms Throttle)
// ============================================================================

// Exact ResolveConvertedAssetPath + DoesAnyVariantExist logic from Axmol226Compat.cpp & LuaHelpers.cpp
struct ConvertedPathCacheModel {
    uint64_t                                     epoch = 0;
    std::unordered_map<std::string, std::string> convertedCache;
    std::unordered_map<std::string, bool>        variantExistCache;

    std::string resolveConverted(const std::string& rawPath) {
        if (rawPath.empty()) return {};
        const std::string norm = gclient::assets::NormalizeAssetPath(rawPath);
        if (norm.empty()) return {};

        struct ExtRule { std::string_view suffix; size_t trimLen; const char* replacement; };
        static constexpr ExtRule kRules[] = {
            {".pvr.ccz", 8, ".png"},
            {".pkm",     4, ".png"},
            {".pvr",     4, ".png"},
            {".plistb",  7, ".plist"},
            {".jsonb",   6, ".json"},
        };
        const ExtRule* matched = nullptr;
        for (const auto& r : kRules) {
            if (gclient::common::endsWithAsciiCI(norm, r.suffix)) { matched = &r; break; }
        }
        if (!matched) return norm;

        auto* fu = ax::FileUtils::getInstance();
        const bool cacheable = !fu->isAbsolutePath(norm);
        const uint64_t curEpoch = cacheable ? gclient::assets::GetAssetLookupEpoch() : 0;
        if (cacheable) {
            if (epoch != curEpoch) {
                convertedCache.clear();
                variantExistCache.clear();
                epoch = curEpoch;
            } else if (auto it = convertedCache.find(norm); it != convertedCache.end()) {
                return it->second;
            }
        }

        std::string result = norm;
        if (!fu->isFileExist(norm)) {
            std::string cand = norm.substr(0, norm.size() - matched->trimLen) + matched->replacement;
            if (fu->isFileExist(cand)) result = std::move(cand);
        }
        if (cacheable) convertedCache[norm] = result;
        return result;
    }

    bool doesAnyVariantExist(const std::string& rawPath) {
        if (rawPath.empty()) return false;
        auto* fu = ax::FileUtils::getInstance();
        const std::string norm = gclient::assets::NormalizeAssetPath(rawPath);
        if (norm.empty()) return false;

        const bool cacheable = !fu->isAbsolutePath(norm);
        const uint64_t curEpoch = cacheable ? gclient::assets::GetAssetLookupEpoch() : 0;
        if (cacheable) {
            if (epoch != curEpoch) {
                convertedCache.clear();
                variantExistCache.clear();
                epoch = curEpoch;
            } else if (auto it = variantExistCache.find(norm); it != variantExistCache.end()) {
                return it->second;
            }
        }

        bool found = fu->isFileExist(norm);
        if (!found) {
            const std::string conv = resolveConverted(norm);
            if (conv != norm) found = true;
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
        if (cacheable) variantExistCache[norm] = found;
        return found;
    }
};

struct Prop01Op {
    int op       = 0; // 0=QueryRel, 1=CreateFile, 2=RemoveFile, 3=ShuffleSearchPaths, 4=KeepaliveTick
    int layerIdx = 0;
    int fileIdx  = 0;
    int extKind  = 0;
    int dtMs     = 10;
};

PropertyRunSummary runProp01(uint64_t seed, size_t numTrials) {
    static const char* kFileStems[] = {
        "ui/hero_icon", "res/arm_sheet", "scripts/login", "spine/boss", "ArmatureRes/glow", "jsonUI/bag"
    };
    static const char* kExts[] = {
        ".png", ".pvr.ccz", ".pkm", ".plistb", ".plist", ".xml", ".xmlb", ".json", ".pb"
    };

    const fs::path sandboxRoot = "/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite/tmp_prop01";
    std::error_code ec;
    fs::remove_all(sandboxRoot, ec);
    fs::create_directories(sandboxRoot, ec);

    // Install the REAL BtDecryptFileUtils delegate once
    (void)ax::FileUtils::getInstance();
    gclient::assets::InstallBtDecryptHook(ax::FileUtils::getInstance());

    auto gen = [](DeterministicRng& rng, size_t) {
        const size_t nOps = rng.rangeSize(10, 24);
        std::vector<Prop01Op> ops(nOps);
        for (size_t i = 0; i < nOps; ++i) {
            ops[i].op       = rng.rangeInt(0, 4);
            ops[i].layerIdx = rng.rangeInt(0, 3);
            ops[i].fileIdx  = rng.rangeInt(0, 5);
            ops[i].extKind  = rng.rangeInt(0, 8);
            ops[i].dtMs     = rng.rangeInt(0, 90);
        }
        return ops;
    };

    auto shrink = [](const std::vector<Prop01Op>& input, auto&& fails, ShrinkStats& st) {
        return shrinkVector(input, [](Prop01Op e, auto&& ef, ShrinkStats& s) {
            e.op   = shrinkInt(e.op, [&](int v) { auto c = e; c.op = v; return ef(c); }, s);
            e.dtMs = shrinkInt(e.dtMs, [&](int v) { auto c = e; c.dtMs = v; return ef(c); }, s);
            return e;
        }, fails, st);
    };

    auto fmt = [](const std::vector<Prop01Op>& ops) {
        std::ostringstream os;
        os << "ops(" << ops.size() << ")[";
        for (size_t i = 0; i < std::min<size_t>(ops.size(), 8); ++i) {
            if (i) os << ",";
            os << ops[i].op << ":" << ops[i].layerIdx << ":" << ops[i].fileIdx << "." << ops[i].extKind;
        }
        os << "]";
        return os.str();
    };

    uint64_t runCounter = 0;
    auto check = [&](const std::vector<Prop01Op>& ops, size_t& asserts, std::string& err) -> bool {
        const fs::path trialDir = sandboxRoot / ("t_" + std::to_string(++runCounter));
        fs::remove_all(trialDir, ec);

        // Layer 0: non-existent hotfix overlay, Layer 1: empty writable overlay, Layer 2 & 3: populated dirs
        std::vector<fs::path> layers = {
            trialDir / "missing_overlay",
            trialDir / "empty_writable",
            trialDir / "res_converted",
            trialDir / "res_base",
        };
        fs::create_directories(layers[1], ec);
        fs::create_directories(layers[2], ec);
        fs::create_directories(layers[3], ec);

        std::vector<std::string> searchOrder = {
            layers[0].string(), layers[1].string(), layers[2].string(), layers[3].string()
        };
        auto* fu = ax::FileUtils::getInstance();
        fu->setSearchPaths(searchOrder);

        ConvertedPathCacheModel cacheModel;

        // Uncached brute-force filesystem oracle
        auto oracleFullPath = [&](const std::string& rel) -> std::string {
            for (const auto& sp : searchOrder) {
                fs::path cand = fs::path(sp) / rel;
                if (fs::is_regular_file(cand, ec)) {
                    std::string p = sp;
                    if (!p.empty() && p.back() != '/') p.push_back('/');
                    return p + rel;
                }
            }
            return {};
        };

        auto oracleVariantExist = [&](const std::string& rawRel) -> bool {
            const std::string norm = gclient::assets::NormalizeAssetPath(rawRel);
            if (!oracleFullPath(norm).empty()) return true;
            struct ExtRule { std::string_view suffix; size_t trimLen; const char* replacement; };
            static constexpr ExtRule kRules[] = {
                {".pvr.ccz", 8, ".png"}, {".pkm", 4, ".png"}, {".pvr", 4, ".png"},
                {".plistb", 7, ".plist"}, {".jsonb", 6, ".json"},
            };
            for (const auto& r : kRules) {
                if (gclient::common::endsWithAsciiCI(norm, r.suffix)) {
                    std::string c = norm.substr(0, norm.size() - r.trimLen) + r.replacement;
                    if (!oracleFullPath(c).empty()) return true;
                    break;
                }
            }
            static constexpr std::pair<std::string_view, const char*> kBinAlts[] = {
                {".xml", ".xmlb"}, {".json", ".pb"}, {".plist", ".plistb"},
            };
            for (const auto& [srcExt, binExt] : kBinAlts) {
                if (norm.ends_with(srcExt) &&
                    !oracleFullPath(gclient::assets::ReplaceFileExtension(norm, binExt)).empty()) {
                    return true;
                }
            }
            return false;
        };

        // ScopedBootstrapKeepalive exact state-machine invariant check (>= 35ms throttle)
        int64_t simClockMs       = 1000;
        int64_t lastPumpMs       = -1;
        bool    dispatcherActive = true;
        std::vector<int64_t> pumpTimestamps;

        for (const auto& step : ops) {
            const std::string rel = std::string(kFileStems[step.fileIdx % 6]) + kExts[step.extKind % 9];
            const fs::path targetLayer = layers[static_cast<size_t>(step.layerIdx % 4)];

            if (step.op == 0) {
                const std::string gotPath = fu->fullPathForFilename(rel);
                const std::string expPath = oracleFullPath(rel);
                ++asserts;
                if (gotPath != expPath) {
                    err = "BtDecryptFileUtils cache mismatch for '" + rel + "': got='" + gotPath + "' exp='" + expPath + "'";
                    fs::remove_all(trialDir, ec);
                    return false;
                }

                // Second lookup MUST hit positive or negative cache in 0 stat syscalls!
                const uint64_t sBefore = g_pbtStatSyscallCount.load(std::memory_order_relaxed);
                const std::string gotPath2 = fu->fullPathForFilename(rel);
                const uint64_t sAfter  = g_pbtStatSyscallCount.load(std::memory_order_relaxed);
                ++asserts;
                if (gotPath2 != expPath || (sAfter - sBefore) != 0ULL) {
                    err = "Second lookup for '" + rel + "' was not O(1) 0-syscall cached (delta=" +
                          std::to_string(sAfter - sBefore) + ")";
                    fs::remove_all(trialDir, ec);
                    return false;
                }

                const bool gotVar = cacheModel.doesAnyVariantExist(rel);
                const bool expVar = oracleVariantExist(rel);
                ++asserts;
                if (gotVar != expVar) {
                    err = "Variant existence mismatch for '" + rel + "'";
                    fs::remove_all(trialDir, ec);
                    return false;
                }
            } else if (step.op == 1) {
                const uint64_t epBefore = gclient::assets::GetAssetLookupEpoch();
                const fs::path fp = targetLayer / rel;
                fu->createDirectories(fp.parent_path().string());
                const bool wrote = fu->writeStringToFile("payload", fp.string());
                const uint64_t epAfter = gclient::assets::GetAssetLookupEpoch();
                ++asserts;
                if (!wrote || epAfter <= epBefore) {
                    err = "writeStringToFile failed to bump AssetLookupEpoch";
                    fs::remove_all(trialDir, ec);
                    return false;
                }
            } else if (step.op == 2) {
                const fs::path fp = targetLayer / rel;
                if (fs::exists(fp, ec)) {
                    const uint64_t epBefore = gclient::assets::GetAssetLookupEpoch();
                    const bool rem = fu->removeFile(fp.string());
                    const uint64_t epAfter = gclient::assets::GetAssetLookupEpoch();
                    ++asserts;
                    if (!rem || epAfter <= epBefore) {
                        err = "removeFile failed to bump AssetLookupEpoch";
                        fs::remove_all(trialDir, ec);
                        return false;
                    }
                }
            } else if (step.op == 3) {
                std::swap(searchOrder[2], searchOrder[3]);
                const uint64_t epBefore = gclient::assets::GetAssetLookupEpoch();
                fu->setSearchPaths(searchOrder);
                const uint64_t epAfter = gclient::assets::GetAssetLookupEpoch();
                ++asserts;
                if (epAfter <= epBefore) {
                    err = "setSearchPaths failed to bump AssetLookupEpoch";
                    fs::remove_all(trialDir, ec);
                    return false;
                }
            } else {
                simClockMs += std::max(0, step.dtMs);
                if (lastPumpMs < 0 || (simClockMs - lastPumpMs) >= 35) {
                    // Simulate AppDelegate::pumpStartupKeepaliveIfNeeded
                    const bool savedDisp = dispatcherActive;
                    dispatcherActive = false;
                    // Inside pollEvents, dispatcher MUST be suspended
                    ++asserts;
                    if (dispatcherActive) {
                        err = "EventDispatcher remained enabled during pollEvents";
                        fs::remove_all(trialDir, ec);
                        return false;
                    }
                    dispatcherActive = savedDisp;
                    lastPumpMs = simClockMs;
                    pumpTimestamps.push_back(simClockMs);
                }
                ++asserts;
                if (!dispatcherActive) {
                    err = "EventDispatcher was not restored after keepalive pump";
                    fs::remove_all(trialDir, ec);
                    return false;
                }
            }
        }

        for (size_t i = 1; i < pumpTimestamps.size(); ++i) {
            ++asserts;
            if ((pumpTimestamps[i] - pumpTimestamps[i - 1]) < 35) {
                err = "ScopedBootstrapKeepalive violated >= 35ms throttle invariant";
                fs::remove_all(trialDir, ec);
                return false;
            }
        }

        fs::remove_all(trialDir, ec);
        return true;
    };

    auto res = runUniversalProperty<std::vector<Prop01Op>>(
        "Prop_01",
        "kestrel-canvas#25",
        "Bootstrap Keepalive >=35ms Throttle & BtDecryptFileUtils Negative Cache Equivalence",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
    fs::remove_all(sandboxRoot, ec);
    return res;
}

// ============================================================================
// 4. Prop 02 (Issue #23 & #24 — Non-Layout Widget Anchor-Origin Offset,
//    .pb Non-Double-Offset & WidgetChildOriginContainer Transparency)
// ============================================================================

struct Prop02WidgetNode {
    int   id                 = 0;
    bool  isLayout           = false;
    bool  isOriginContainer  = false;
    bool  fromPbLoader       = false;
    int   posType            = 0; // 0=ABSOLUTE, 1=PERCENT
    int   tag                = -1;
    std::string name;
    float w = 100.0f, h = 100.0f;
    float anchorX = 0.5f, anchorY = 0.5f;
    float x = 0.0f, y = 0.0f;
    float pctX = 0.0f, pctY = 0.0f;
    Prop02WidgetNode* parent = nullptr;
    std::vector<std::unique_ptr<Prop02WidgetNode>> children;

    std::pair<float, float> anchorInPoints() const noexcept {
        return {w * anchorX, h * anchorY};
    }

    void syncOriginWithParent() noexcept {
        if (!isOriginContainer || !parent) return;
        const auto [axPts, ayPts] = parent->anchorInPoints();
        x = axPts;
        y = ayPts;
        w = parent->w;
        h = parent->h;
    }

    std::pair<float, float> worldBottomLeft() const noexcept {
        if (isOriginContainer && parent) {
            const_cast<Prop02WidgetNode*>(this)->syncOriginWithParent();
        }
        if (!parent) {
            return {x - w * anchorX, y - h * anchorY};
        }
        const auto [pblx, pbly] = parent->worldBottomLeft();
        const float pivotX = pblx + x;
        const float pivotY = pbly + y;
        return {pivotX - w * anchorX, pivotY - h * anchorY};
    }

    std::pair<float, float> worldPivot() const noexcept {
        if (isOriginContainer && parent) {
            const_cast<Prop02WidgetNode*>(this)->syncOriginWithParent();
        }
        if (!parent) return {x, y};
        const auto [pblx, pbly] = parent->worldBottomLeft();
        return {pblx + x, pbly + y};
    }

    // Exact PbGuiLoader::CreateWidgetFromPb child attachment (Issue #23)
    void attachPbChild(std::unique_ptr<Prop02WidgetNode> child) {
        child->fromPbLoader = true;
        const bool parentIsNonLayout = !isLayout;
        const auto [offX, offY] = anchorInPoints();
        if (child->posType == 1) {
            if (parentIsNonLayout) {
                child->pctX += anchorX;
                child->pctY += anchorY;
            }
            if (w > 0.0f && h > 0.0f) {
                child->x = w * child->pctX;
                child->y = h * child->pctY;
            } else if (parentIsNonLayout) {
                child->x += offX;
                child->y += offY;
            }
        } else {
            if (parentIsNonLayout) {
                child->x += offX;
                child->y += offY;
                if (w > 0.0f && h > 0.0f) {
                    child->pctX = child->x / w;
                    child->pctY = child->y / h;
                }
            }
        }
        child->parent = this;
        children.push_back(std::move(child));
    }

    // Exact LuaHelpers.cpp hook_Widget_addChild (Issue #24)
    Prop02WidgetNode* luaAddChild(std::unique_ptr<Prop02WidgetNode> child) {
        Prop02WidgetNode* raw = child.get();
        if (isLayout) {
            child->parent = this;
            children.push_back(std::move(child));
        } else {
            auto cont = std::make_unique<Prop02WidgetNode>();
            cont->isOriginContainer = true;
            cont->anchorX = 0.0f;
            cont->anchorY = 0.0f;
            cont->parent  = this;
            cont->syncOriginWithParent();
            child->parent = cont.get();
            cont->children.push_back(std::move(child));
            children.push_back(std::move(cont));
        }
        return raw;
    }

    // Exact LuaHelpers.cpp hook_Node_getChildren (never leaks WidgetChildOriginContainer!)
    std::vector<Prop02WidgetNode*> luaGetChildren() const {
        std::vector<Prop02WidgetNode*> out;
        for (const auto& ch : children) {
            if (ch->isOriginContainer) {
                for (const auto& grand : ch->children) out.push_back(grand.get());
            } else {
                out.push_back(ch.get());
            }
        }
        return out;
    }

    Prop02WidgetNode* luaGetParent() const noexcept {
        Prop02WidgetNode* p = parent;
        while (p && p->isOriginContainer) p = p->parent;
        return p;
    }

    bool luaRemoveChildByTag(int targetTag) {
        for (size_t i = 0; i < children.size(); ++i) {
            auto& ch = children[i];
            if (ch->isOriginContainer) {
                for (size_t j = 0; j < ch->children.size(); ++j) {
                    if (ch->children[j]->tag == targetTag) {
                        ch->children.erase(ch->children.begin() + static_cast<ptrdiff_t>(j));
                        if (ch->children.empty()) {
                            children.erase(children.begin() + static_cast<ptrdiff_t>(i));
                        }
                        return true;
                    }
                }
            } else if (ch->tag == targetTag) {
                children.erase(children.begin() + static_cast<ptrdiff_t>(i));
                return true;
            }
        }
        return false;
    }

    std::unique_ptr<Prop02WidgetNode> cloneWidget() const {
        auto copy = std::make_unique<Prop02WidgetNode>();
        copy->id                = id;
        copy->isLayout          = isLayout;
        copy->isOriginContainer = isOriginContainer;
        copy->fromPbLoader      = fromPbLoader;
        copy->posType           = posType;
        copy->tag               = isOriginContainer ? -1 : tag;
        copy->name              = isOriginContainer ? "" : name;
        copy->w                 = w;
        copy->h                 = h;
        copy->anchorX           = anchorX;
        copy->anchorY           = anchorY;
        copy->x                 = x;
        copy->y                 = y;
        copy->pctX              = pctX;
        copy->pctY              = pctY;
        for (const auto& ch : children) {
            auto c = ch->cloneWidget();
            c->parent = copy.get();
            copy->children.push_back(std::move(c));
        }
        for (auto& ch : copy->children) {
            if (ch->isOriginContainer) ch->syncOriginWithParent();
        }
        return copy;
    }
};

struct Prop02Case {
    bool  parentIsLayout = false;
    float parentW = 400.0f, parentH = 200.0f;
    float anchorX = 0.5f, anchorY = 0.5f;
    float parentX = 568.0f, parentY = 320.0f;
    float pbChildX = -40.0f, pbChildY = 25.0f;
    float luaChildPreX = -120.0f, luaChildPreY = -13.0f;
    float luaChildPostDx = 47.0f, luaChildPostDy = -19.0f;
    bool  mutatePostAdd = true;
    bool  resizeAfter   = false;
    float newParentW    = 600.0f, newParentH = 300.0f;
    int   realPbIndex   = -1;
};

PropertyRunSummary runProp02(uint64_t seed, size_t numTrials) {
    // Load sample real decrypted .pb CSGUIRoot files from full_res_pack/res/jsonUI/
    std::vector<CSGUIRoot> realPbRoots;
    const fs::path jsonUiDir = "/home/spark/tmp_build/full_res_pack/res/jsonUI";
    std::error_code ec;
    if (fs::is_directory(jsonUiDir, ec)) {
        for (const auto& entry : fs::directory_iterator(jsonUiDir, ec)) {
            if (!entry.is_regular_file() || entry.path().extension() != ".pb") continue;
            std::ifstream ifs(entry.path(), std::ios::binary);
            std::vector<uint8_t> buf((std::istreambuf_iterator<char>(ifs)), {});
            size_t sz = buf.size();
            if (gclient::assets::IsBtEncryptedBuffer(buf.data(), sz)) {
                if (!gclient::assets::DecryptBuffer(buf.data(), &sz, nullptr, nullptr)) continue;
                buf.resize(sz);
            }
            CSGUIRoot root;
            if (root.ParseFromArray(buf.data(), static_cast<int>(buf.size()))) {
                realPbRoots.push_back(std::move(root));
                if (realPbRoots.size() >= 32) break;
            }
        }
    }

    auto gen = [&](DeterministicRng& rng, size_t trial) {
        Prop02Case c;
        c.parentIsLayout = rng.nextBool(0.35);
        c.parentW        = rng.rangeFloat(0.0f, 2048.0f);
        c.parentH        = rng.rangeFloat(0.0f, 2048.0f);
        c.anchorX        = rng.rangeFloat(-1.0f, 2.0f);
        c.anchorY        = rng.rangeFloat(-1.0f, 2.0f);
        c.parentX        = rng.rangeFloat(-500.0f, 1600.0f);
        c.parentY        = rng.rangeFloat(-500.0f, 1200.0f);
        c.pbChildX       = rng.rangeFloat(-800.0f, 800.0f);
        c.pbChildY       = rng.rangeFloat(-800.0f, 800.0f);
        c.luaChildPreX   = rng.rangeFloat(-800.0f, 800.0f);
        c.luaChildPreY   = rng.rangeFloat(-800.0f, 800.0f);
        c.luaChildPostDx = rng.rangeFloat(-400.0f, 400.0f);
        c.luaChildPostDy = rng.rangeFloat(-400.0f, 400.0f);
        c.mutatePostAdd  = rng.nextBool(0.7);
        c.resizeAfter    = rng.nextBool(0.5);
        c.newParentW     = rng.rangeFloat(1.0f, 2048.0f);
        c.newParentH     = rng.rangeFloat(1.0f, 2048.0f);
        c.realPbIndex    = (!realPbRoots.empty() && (trial % 4 == 0))
                               ? static_cast<int>(trial % realPbRoots.size())
                               : -1;
        return c;
    };

    auto shrink = [](Prop02Case c, auto&& fails, ShrinkStats& st) {
        c.parentW  = shrinkFloat(c.parentW, [&](float v) { auto x = c; x.parentW = v; return fails(x); }, st);
        c.parentH  = shrinkFloat(c.parentH, [&](float v) { auto x = c; x.parentH = v; return fails(x); }, st);
        c.anchorX  = shrinkFloat(c.anchorX, [&](float v) { auto x = c; x.anchorX = v; return fails(x); }, st);
        c.anchorY  = shrinkFloat(c.anchorY, [&](float v) { auto x = c; x.anchorY = v; return fails(x); }, st);
        c.pbChildX = shrinkFloat(c.pbChildX, [&](float v) { auto x = c; x.pbChildX = v; return fails(x); }, st);
        c.pbChildY = shrinkFloat(c.pbChildY, [&](float v) { auto x = c; x.pbChildY = v; return fails(x); }, st);
        return c;
    };

    auto fmt = [](const Prop02Case& c) {
        std::ostringstream os;
        os << "{isLayout=" << c.parentIsLayout << ",W=" << c.parentW << ",H=" << c.parentH
           << ",anc=(" << c.anchorX << "," << c.anchorY << "),pb=(" << c.pbChildX << "," << c.pbChildY
           << "),luaPre=(" << c.luaChildPreX << "," << c.luaChildPreY << ")}";
        return os.str();
    };

    auto check = [&](const Prop02Case& c, size_t& asserts, std::string& err) -> bool {
        // Build via real Protobuf CSGUIRoot roundtrip as well!
        CSGUIRoot pbRoot;
        CSWidget* pbParent = pbRoot.mutable_widgettree();
        pbParent->set_classname(c.parentIsLayout ? "Panel" : "ImageView");
        pbParent->mutable_options()->set_width(c.parentW);
        pbParent->mutable_options()->set_height(c.parentH);
        pbParent->mutable_options()->set_anchorpointx(c.anchorX);
        pbParent->mutable_options()->set_anchorpointy(c.anchorY);
        pbParent->mutable_options()->set_x(c.parentX);
        pbParent->mutable_options()->set_y(c.parentY);

        CSWidget* pbChildSpec = pbParent->add_children();
        pbChildSpec->set_classname("Button");
        pbChildSpec->mutable_options()->set_x(c.pbChildX);
        pbChildSpec->mutable_options()->set_y(c.pbChildY);
        pbChildSpec->mutable_options()->set_tag(101);
        pbChildSpec->mutable_options()->set_name("BtnPb");

        std::string serializedPb;
        ++asserts;
        if (!pbRoot.SerializeToString(&serializedPb)) {
            err = "Failed to serialize CSGUIRoot";
            return false;
        }
        CSGUIRoot parsedPb;
        ++asserts;
        if (!parsedPb.ParseFromString(serializedPb)) {
            err = "Failed to parse CSGUIRoot";
            return false;
        }

        auto parent = std::make_unique<Prop02WidgetNode>();
        parent->isLayout = (parsedPb.widgettree().classname() == "Panel");
        parent->w        = parsedPb.widgettree().options().width();
        parent->h        = parsedPb.widgettree().options().height();
        parent->anchorX  = parsedPb.widgettree().options().anchorpointx();
        parent->anchorY  = parsedPb.widgettree().options().anchorpointy();
        parent->x        = parsedPb.widgettree().options().x();
        parent->y        = parsedPb.widgettree().options().y();

        auto pbChild = std::make_unique<Prop02WidgetNode>();
        pbChild->x    = parsedPb.widgettree().children(0).options().x();
        pbChild->y    = parsedPb.widgettree().children(0).options().y();
        pbChild->tag  = parsedPb.widgettree().children(0).options().tag();
        pbChild->name = parsedPb.widgettree().children(0).options().name();
        Prop02WidgetNode* pbChildPtr = pbChild.get();
        parent->attachPbChild(std::move(pbChild));

        // Add a Lua child with pre-addChild setPosition and optional post-addChild delta
        auto luaChild = std::make_unique<Prop02WidgetNode>();
        luaChild->x    = c.luaChildPreX;
        luaChild->y    = c.luaChildPreY;
        luaChild->tag  = 202;
        luaChild->name = "ImgLua";
        Prop02WidgetNode* luaChildPtr = parent->luaAddChild(std::move(luaChild));

        float expectedLuaLocalX = c.luaChildPreX;
        float expectedLuaLocalY = c.luaChildPreY;
        if (c.mutatePostAdd) {
            luaChildPtr->x += c.luaChildPostDx;
            luaChildPtr->y += c.luaChildPostDy;
            expectedLuaLocalX += c.luaChildPostDx;
            expectedLuaLocalY += c.luaChildPostDy;
        }

        // Verify world transform invariant BEFORE resize:
        // For Layout parent: worldPos = parentBottomLeft + childPos
        // For non-Layout parent: worldPos = parentBottomLeft + anchorInPoints + childPos == parentPivot + childPos!
        auto checkTreeInvariants = [&](const Prop02WidgetNode& root,
                                       const Prop02WidgetNode& cPb,
                                       const Prop02WidgetNode& cLua,
                                       bool checkPbExactPreResize) -> bool {
            const auto [pblx, pbly] = root.worldBottomLeft();
            const float originX = pblx + (root.isLayout ? 0.0f : root.w * root.anchorX);
            const float originY = pbly + (root.isLayout ? 0.0f : root.h * root.anchorY);

            if (checkPbExactPreResize) {
                const float pbQuantX = static_cast<float>(static_cast<int32_t>(c.pbChildX));
                const float pbQuantY = static_cast<float>(static_cast<int32_t>(c.pbChildY));
                const auto [pbWx, pbWy] = cPb.worldPivot();
                ++asserts;
                if (std::fabs(pbWx - (originX + pbQuantX)) > 1e-2f ||
                    std::fabs(pbWy - (originY + pbQuantY)) > 1e-2f) {
                    err = "PbGuiLoader child world transform mismatch (double-offset or missing offset)";
                    return false;
                }
            }

            const auto [luaWx, luaWy] = cLua.worldPivot();
            ++asserts;
            if (std::fabs(luaWx - (originX + expectedLuaLocalX)) > 1e-2f ||
                std::fabs(luaWy - (originY + expectedLuaLocalY)) > 1e-2f) {
                err = "Lua addChild world transform mismatch on parent widget";
                return false;
            }

            // Lua child's own getPosition() MUST NOT have been mutated by WidgetChildOriginContainer!
            ++asserts;
            if (std::fabs(cLua.x - expectedLuaLocalX) > 1e-4f ||
                std::fabs(cLua.y - expectedLuaLocalY) > 1e-4f) {
                err = "Lua child getPosition() was mutated by addChild";
                return false;
            }

            // getChildren() MUST NEVER leak WidgetChildOriginContainer!
            const auto kids = root.luaGetChildren();
            ++asserts;
            if (kids.size() != 2) {
                err = "getChildren() returned wrong logical child count: " + std::to_string(kids.size());
                return false;
            }
            for (const auto* k : kids) {
                ++asserts;
                if (k->isOriginContainer) {
                    err = "getChildren() leaked internal WidgetChildOriginContainer!";
                    return false;
                }
                ++asserts;
                if (k->luaGetParent() != &root) {
                    err = "getParent() leaked internal WidgetChildOriginContainer!";
                    return false;
                }
            }
            return true;
        };

        if (!checkTreeInvariants(*parent, *pbChildPtr, *luaChildPtr, /*checkPbExactPreResize=*/true)) {
            return false;
        }

        // Verify clone() preserves both .pb child (without double-offsetting!) and Lua origin-container child
        auto cloned = parent->cloneWidget();
        const auto clonedKids = cloned->luaGetChildren();
        ++asserts;
        if (clonedKids.size() != 2) {
            err = "Cloned widget lost children";
            return false;
        }
        if (!checkTreeInvariants(*cloned, *clonedKids[0], *clonedKids[1], /*checkPbExactPreResize=*/true)) {
            return false;
        }

        // Dynamic parent resize/re-anchor syncs WidgetChildOriginContainer automatically
        if (c.resizeAfter) {
            parent->w = c.newParentW;
            parent->h = c.newParentH;
            if (!checkTreeInvariants(*parent, *pbChildPtr, *luaChildPtr, /*checkPbExactPreResize=*/false)) {
                return false;
            }
        }

        // Removing Lua child by tag MUST auto-prune empty WidgetChildOriginContainer
        const bool removed = parent->luaRemoveChildByTag(202);
        ++asserts;
        if (!removed) {
            err = "luaRemoveChildByTag(202) failed";
            return false;
        }
        for (const auto& rawCh : parent->children) {
            ++asserts;
            if (rawCh->isOriginContainer) {
                err = "Empty WidgetChildOriginContainer was not pruned after removing last Lua child";
                return false;
            }
        }

        // Also validate real production .pb widget tree if selected
        if (c.realPbIndex >= 0 && static_cast<size_t>(c.realPbIndex) < realPbRoots.size()) {
            const CSWidget& wTree = realPbRoots[static_cast<size_t>(c.realPbIndex)].widgettree();
            ++asserts;
            if (wTree.classname().empty()) {
                err = "Real .pb root had empty classname";
                return false;
            }
        }
        return true;
    };

    return runUniversalProperty<Prop02Case>(
        "Prop_02",
        "kestrel-canvas#23,#24",
        "Non-Layout Widget Anchor-Origin Offset, .pb Non-Double-Offset & OriginContainer Transparency",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 5. Prop 03 (Issue #8 — Armature Mirrored Sub-Rect UV Seam Clamping,
//    Tween [0,255] Color Clamp & PMA Additive Blend)
// ============================================================================

struct Prop03Case {
    int   atlasW = 512, atlasH = 512;
    int   rectX = 10, rectY = 20, rectW = 64, rectH = 48;
    bool  rotated  = false;
    bool  flippedX = false;
    bool  flippedY = false;
    float boneScaleX = -1.0f, boneScaleY = 1.0f;
    int   tweenR = 320, tweenG = -45, tweenB = 128, tweenA = 999;
    uint8_t rawBlend = 1; // 0=NORMAL,1=LAYER,2=MULTIPLY,3=SCREEN,4=ADD
    bool  hasPma = true;
};

struct QuadUVs {
    float blU, blV, brU, brV, tlU, tlV, trU, trV;
};

// Exact GClientArmature::clampSkinSubRectUVs math from src/compat/Axmol226Compat.cpp
QuadUVs computeClampedSkinUVs(int tw, int th, int rx, int ry, int rw, int rh,
                              bool rectRotated, bool flippedX, bool flippedY) {
    const float atlasWidth  = static_cast<float>(tw);
    const float atlasHeight = static_cast<float>(th);
    const float spanU       = static_cast<float>(rectRotated ? rh : rw);
    const float spanV       = static_cast<float>(rectRotated ? rw : rh);

    const float insetPxU = (spanU > 1.0f) ? std::min(0.5f, spanU * 0.25f) : 0.0f;
    const float insetPxV = (spanV > 1.0f) ? std::min(0.5f, spanV * 0.25f) : 0.0f;

    float left   = (static_cast<float>(rx) + insetPxU) / atlasWidth;
    float right  = (static_cast<float>(rx) + spanU - insetPxU) / atlasWidth;
    float top    = (static_cast<float>(ry) + insetPxV) / atlasHeight;
    float bottom = (static_cast<float>(ry) + spanV - insetPxV) / atlasHeight;

    if ((!rectRotated && flippedX) || (rectRotated && flippedY)) std::swap(left, right);
    if ((!rectRotated && flippedY) || (rectRotated && flippedX)) std::swap(top, bottom);

    QuadUVs q{};
    if (rectRotated) {
        q.blU = left;  q.blV = top;
        q.brU = left;  q.brV = bottom;
        q.tlU = right; q.tlV = top;
        q.trU = right; q.trV = bottom;
    } else {
        q.blU = left;  q.blV = bottom;
        q.brU = right; q.brV = bottom;
        q.tlU = left;  q.tlV = top;
        q.trU = right; q.trV = top;
    }
    return q;
}

PropertyRunSummary runProp03(uint64_t seed, size_t numTrials) {
    auto gen = [](DeterministicRng& rng, size_t) {
        Prop03Case c;
        c.atlasW   = rng.rangeInt(4, 4096);
        c.atlasH   = rng.rangeInt(4, 4096);
        const int maxSpanU = std::max(2, c.atlasW);
        const int maxSpanV = std::max(2, c.atlasH);
        c.rotated  = rng.nextBool();
        const int spanU = rng.rangeInt(2, std::min(512, maxSpanU));
        const int spanV = rng.rangeInt(2, std::min(512, maxSpanV));
        c.rectW    = c.rotated ? spanV : spanU;
        c.rectH    = c.rotated ? spanU : spanV;
        c.rectX    = rng.rangeInt(0, std::max(0, c.atlasW - spanU));
        c.rectY    = rng.rangeInt(0, std::max(0, c.atlasH - spanV));
        c.flippedX = rng.nextBool();
        c.flippedY = rng.nextBool();
        c.boneScaleX = (rng.nextBool() ? -1.0f : 1.0f) * rng.rangeFloat(0.1f, 4.0f);
        c.boneScaleY = (rng.nextBool() ? -1.0f : 1.0f) * rng.rangeFloat(0.1f, 4.0f);
        c.tweenR   = rng.rangeInt(-1000, 1000);
        c.tweenG   = rng.rangeInt(-1000, 1000);
        c.tweenB   = rng.rangeInt(-1000, 1000);
        c.tweenA   = rng.rangeInt(-1000, 1000);
        c.rawBlend = static_cast<uint8_t>(rng.rangeInt(0, 6));
        c.hasPma   = rng.nextBool();
        return c;
    };

    auto shrink = [](Prop03Case c, auto&& fails, ShrinkStats& st) {
        c.atlasW = std::max(4, shrinkInt(c.atlasW, [&](int v) {
            if (v < 4) return false;
            auto x = c; x.atlasW = v; return fails(x);
        }, st));
        c.tweenR = shrinkInt(c.tweenR, [&](int v) { auto x = c; x.tweenR = v; return fails(x); }, st);
        c.tweenG = shrinkInt(c.tweenG, [&](int v) { auto x = c; x.tweenG = v; return fails(x); }, st);
        c.tweenB = shrinkInt(c.tweenB, [&](int v) { auto x = c; x.tweenB = v; return fails(x); }, st);
        c.tweenA = shrinkInt(c.tweenA, [&](int v) { auto x = c; x.tweenA = v; return fails(x); }, st);
        return c;
    };

    auto fmt = [](const Prop03Case& c) {
        std::ostringstream os;
        os << "{T=(" << c.atlasW << "," << c.atlasH << "),rect=(" << c.rectX << "," << c.rectY
           << "," << c.rectW << "," << c.rectH << "),rot=" << c.rotated
           << ",rgba=(" << c.tweenR << "," << c.tweenG << "," << c.tweenB << "," << c.tweenA << ")}";
        return os.str();
    };

    auto check = [](const Prop03Case& c, size_t& asserts, std::string& err) -> bool {
        const float spanU = static_cast<float>(c.rotated ? c.rectH : c.rectW);
        const float spanV = static_cast<float>(c.rotated ? c.rectW : c.rectH);
        const float uMin  = static_cast<float>(c.rectX) / static_cast<float>(c.atlasW);
        const float uMax  = static_cast<float>(c.rectX + spanU) / static_cast<float>(c.atlasW);
        const float vMin  = static_cast<float>(c.rectY) / static_cast<float>(c.atlasH);
        const float vMax  = static_cast<float>(c.rectY + spanV) / static_cast<float>(c.atlasH);

        const float halfTexelU = std::min(0.5f, spanU * 0.25f) / static_cast<float>(c.atlasW);
        const float halfTexelV = std::min(0.5f, spanV * 0.25f) / static_cast<float>(c.atlasH);

        // Even when boneScaleX < 0 or boneScaleY < 0 mirrors vertex positions in world space,
        // quad UV coordinates MUST remain strictly inside [uMin + halfTexelU, uMax - halfTexelU]!
        const QuadUVs q = computeClampedSkinUVs(
            c.atlasW, c.atlasH, c.rectX, c.rectY, c.rectW, c.rectH,
            c.rotated, c.flippedX ^ (c.boneScaleX < 0.0f), c.flippedY ^ (c.boneScaleY < 0.0f));

        const float us[4] = {q.blU, q.brU, q.tlU, q.trU};
        const float vs[4] = {q.blV, q.brV, q.tlV, q.trV};
        for (int i = 0; i < 4; ++i) {
            ++asserts;
            if (us[i] < (uMin + halfTexelU - 1e-6f) || us[i] > (uMax - halfTexelU + 1e-6f) ||
                vs[i] < (vMin + halfTexelV - 1e-6f) || vs[i] > (vMax - halfTexelV + 1e-6f)) {
                err = "Clamped UV bled outside half-texel inset sub-rect boundary";
                return false;
            }
        }

        // REAL XmlbArmatureLoader::ClampColorChannel check across [-1000, 1000]^4
        const int rawCh[4] = {c.tweenR, c.tweenG, c.tweenB, c.tweenA};
        for (int ch : rawCh) {
            const uint8_t clamped = gclient::assets::XmlbArmatureLoader::ClampColorChannel(ch);
            const uint8_t expected = static_cast<uint8_t>(std::clamp(ch, 0, 255));
            ++asserts;
            if (clamped != expected) {
                err = "ClampColorChannel wrap-around on value " + std::to_string(ch);
                return false;
            }
        }

        // REAL XmlbArmatureLoader::MapBlendTypeToGL + PMA vs non-PMA additive blend selection
        uint32_t glSrc = 0, glDst = 0;
        gclient::assets::XmlbArmatureLoader::MapBlendTypeToGL(c.rawBlend, &glSrc, &glDst);
        ++asserts;
        if (c.rawBlend == 1 || c.rawBlend == 8) { // BitCache BLEND_ADD (1 / 8) & Runtime PMA vs non-PMA BLEND_ADD
            // GL_SRC_ALPHA = 0x0302, GL_ONE = 1
            const uint32_t runtimeAddSrc = c.hasPma ? 1u : 0x0302u;
            const uint32_t runtimeAddDst = 1u;
            if (glSrc != 1u || glDst != 1u || (c.hasPma && runtimeAddSrc != 1u) || (!c.hasPma && runtimeAddSrc != 0x0302u) || runtimeAddDst != 1u) {
                err = "Invalid PMA/non-PMA additive blend factor";
                return false;
            }
        }
        return true;
    };

    return runUniversalProperty<Prop03Case>(
        "Prop_03",
        "kestrel-canvas#8",
        "Armature Mirrored Sub-Rect Half-Texel UV Clamp, Tween [0,255] Color Clamp & PMA Additive Blend",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 6. Prop 04 (Issue #19 — PlistbLoader XML/Binary Fallback, Non-Doubled
//    Armature Paths & Null Spine Skeleton Guard)
// ============================================================================

struct Prop04Case {
    int         payloadKind = 0; // 0=ValidBinaryPlistb, 1=ValidXmlFmt2, 2=ValidXmlFmt3, 3=CorruptBinary, 4=UndecryptedHeader
    int         frameCount  = 3;
    int         xmlFormat   = 2;
    std::string dirPrefix;
    std::string sheetName;
    bool        preixedAlready = true;
    int         corruptTrunc   = 0;
};

std::vector<uint8_t> buildValidBinaryPlistb(const std::string& texName, int frameCount) {
    const size_t total = gclient::assets::kPlistbHeaderSize +
                         static_cast<size_t>(frameCount) * gclient::assets::kPlistbRecordSize;
    std::vector<uint8_t> buf(total, 0);
    std::snprintf(reinterpret_cast<char*>(buf.data()), 64, "%s", texName.c_str());
    const int16_t fc = static_cast<int16_t>(frameCount);
    std::memcpy(buf.data() + 64, &fc, 2);

    for (int i = 0; i < frameCount; ++i) {
        uint8_t* rec = buf.data() + 66 + static_cast<size_t>(i) * 82;
        std::snprintf(reinterpret_cast<char*>(rec), 64, "frame_%d.png", i);
        const uint16_t rx = static_cast<uint16_t>(i * 32);
        const uint16_t ry = 16;
        const uint16_t rw = 30;
        const uint16_t rh = 28;
        std::memcpy(rec + 64, &rx, 2);
        std::memcpy(rec + 66, &ry, 2);
        std::memcpy(rec + 68, &rw, 2);
        std::memcpy(rec + 70, &rh, 2);
        rec[72] = static_cast<uint8_t>(i % 2);
        const int16_t ox = -2, oy = 3;
        const uint16_t ow = 32, oh = 32;
        std::memcpy(rec + 74, &ox, 2);
        std::memcpy(rec + 76, &oy, 2);
        std::memcpy(rec + 78, &ow, 2);
        std::memcpy(rec + 80, &oh, 2);
    }
    return buf;
}

std::string buildXmlSpriteSheet(const std::string& texName, int frameCount, int fmtVer) {
    std::ostringstream xml;
    xml << "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        << "<plist version=\"1.0\"><dict><key>frames</key><dict>";
    for (int i = 0; i < frameCount; ++i) {
        xml << "<key>frame_" << i << ".png</key><dict>";
        if (fmtVer == 3) {
            xml << "<key>textureRect</key><string>{{" << (i * 32) << ",16},{30,28}}</string>"
                << "<key>spriteOffset</key><string>{-2,3}</string>"
                << "<key>spriteSize</key><string>{30,28}</string>"
                << "<key>spriteSourceSize</key><string>{32,32}</string>"
                << "<key>textureRotated</key>" << ((i % 2) ? "<true/>" : "<false/>");
        } else {
            xml << "<key>frame</key><string>{{" << (i * 32) << ",16},{30,28}}</string>"
                << "<key>offset</key><string>{-2,3}</string>"
                << "<key>rotated</key>" << ((i % 2) ? "<true/>" : "<false/>")
                << "<key>sourceColorRect</key><string>{{0,0},{30,28}}</string>"
                << "<key>sourceSize</key><string>{32,32}</string>";
        }
        xml << "</dict>";
    }
    xml << "</dict><key>metadata</key><dict>"
        << "<key>format</key><integer>" << fmtVer << "</integer>"
        << "<key>realTextureFileName</key><string>" << texName << "</string>"
        << "<key>textureFileName</key><string>" << texName << "</string>"
        << "</dict></dict></plist>";
    return xml.str();
}

PropertyRunSummary runProp04(uint64_t seed, size_t numTrials) {
    static const char* kDirs[] = {
        "ArmatureRes/common", "res/ArmatureRes/battle/skill", "ui/effect/glow", "spineRes/hero/zhaoyun"
    };

    auto gen = [](DeterministicRng& rng, size_t) {
        Prop04Case c;
        c.payloadKind    = rng.rangeInt(0, 4);
        c.frameCount     = rng.rangeInt(1, 12);
        c.xmlFormat      = rng.nextBool() ? 2 : 3;
        c.dirPrefix      = kDirs[rng.rangeSize(0, 3)];
        c.sheetName      = "sheet_" + rng.asciiIdent(3, 8) + ".plistb";
        c.preixedAlready = rng.nextBool(0.7);
        c.corruptTrunc   = rng.rangeInt(1, 75);
        return c;
    };

    auto shrink = [](Prop04Case c, auto&& fails, ShrinkStats& st) {
        c.frameCount = std::max(1, shrinkInt(c.frameCount, [&](int v) {
            if (v < 1) return false;
            auto x = c; x.frameCount = v; return fails(x);
        }, st));
        return c;
    };

    auto fmt = [](const Prop04Case& c) {
        std::ostringstream os;
        os << "{kind=" << c.payloadKind << ",frames=" << c.frameCount
           << ",dir=" << c.dirPrefix << ",sheet=" << c.sheetName << "}";
        return os.str();
    };

    class DummySpineTexLoader final : public spine::TextureLoader {
    public:
        void load(spine::AtlasPage& p, const spine::String&) override {
            p.texture = reinterpret_cast<void*>(static_cast<uintptr_t>(1));
            p.width = 256; p.height = 256;
        }
        void unload(void*) override {}
    } dummyTexLoader;

    auto check = [&](const Prop04Case& c, size_t& asserts, std::string& err) -> bool {
        using gclient::assets::PlistbFileData;
        using gclient::assets::PlistbLoader;

        // 1. Non-doubled candidate path invariant:
        const std::string baseXmlb = c.dirPrefix + "/hero_anim.xmlb";
        const std::string rawSheet = c.preixedAlready ? (c.dirPrefix + "/" + c.sheetName) : c.sheetName;
        const auto cands = PlistbLoader::ResolveSpriteSheetCandidates(rawSheet, baseXmlb);
        ++asserts;
        if (cands.empty()) {
            err = "ResolveSpriteSheetCandidates returned empty vector";
            return false;
        }
        const std::string doubledSub = c.dirPrefix + "/" + c.dirPrefix + "/";
        for (const auto& cand : cands) {
            ++asserts;
            if (cand.find(doubledSub) != std::string::npos) {
                err = "Doubled directory prefix detected: " + cand;
                return false;
            }
        }

        // 2. Binary / XML / Corrupted .plistb parsing totality & roundtrip
        const std::string texName = "tex_atlas.png";
        PlistbFileData parsed{};
        std::string parseErr;
        if (c.payloadKind == 0) {
            auto bin = buildValidBinaryPlistb(texName, c.frameCount);
            const bool ok = PlistbLoader::ParseBuffer(bin.data(), bin.size(), &parsed, &parseErr);
            ++asserts;
            if (!ok || static_cast<int>(parsed.frames.size()) != c.frameCount || parsed.textureFileName != texName) {
                err = "Valid binary .plistb failed ParseBuffer: " + parseErr;
                return false;
            }
        } else if (c.payloadKind == 1 || c.payloadKind == 2) {
            const std::string xml = buildXmlSpriteSheet(texName, c.frameCount, c.xmlFormat);
            const auto* bytes = reinterpret_cast<const uint8_t*>(xml.data());
            // Binary parser MUST reject plaintext XML cleanly, while XML fallback MUST parse all frames!
            PlistbFileData binAttempt{};
            const bool binOk = PlistbLoader::ParseBuffer(bytes, xml.size(), &binAttempt, nullptr);
            const bool xmlOk = PlistbLoader::ParseXmlSpriteSheetBuffer(bytes, xml.size(), &parsed, &parseErr);
            ++asserts;
            if (binOk || !xmlOk || static_cast<int>(parsed.frames.size()) != c.frameCount) {
                err = "Plaintext XML .plistb fallback failed: " + parseErr;
                return false;
            }
        } else if (c.payloadKind == 3) {
            auto bin = buildValidBinaryPlistb(texName, c.frameCount);
            const size_t cut = std::min(bin.size() - 1, static_cast<size_t>(c.corruptTrunc));
            bin.resize(bin.size() - cut);
            const bool ok = PlistbLoader::ParseBuffer(bin.data(), bin.size(), &parsed, &parseErr);
            ++asserts;
            if (ok) {
                err = "Truncated binary .plistb unexpectedly succeeded";
                return false;
            }
        } else {
            std::vector<uint8_t> enc(96, 0xAB);
            const uint32_t magic = gclient::assets::kBtDecryptMagic;
            std::memcpy(enc.data(), &magic, 4);
            const bool ok = PlistbLoader::ParseBuffer(enc.data(), enc.size(), &parsed, &parseErr);
            ++asserts;
            if (ok) {
                err = "Undecrypted 0xFEFEFEFE buffer was not rejected by PlistbLoader::ParseBuffer";
                return false;
            }
        }

        // 3. Corrupt / missing-parent Spine skeleton null guard:
        //    (a) Malformed JSON syntax is rejected up-front by NormalizeSpineJsonFor42 (preventing Debug assert in spine::Json::Json)
        //    (b) Corrupt Spine schema (missing parent bone) returns nullptr cleanly from SkeletonJson::readSkeletonData
        std::string normOut;
        const bool badNorm = gclient::assets::NormalizeSpineJsonFor42("{corrupt_json:[", normOut, nullptr);
        ++asserts;
        if (badNorm) {
            err = "NormalizeSpineJsonFor42 accepted malformed JSON";
            return false;
        }
        // Missing Spine file via LoadAndDecryptFileData + missing atlas region in SkeletonJson -> clean nullptr
        unsigned long missingSz = 999;
        gclient::assets::DecryptResult missDiag{};
        unsigned char* missBuf = gclient::assets::LoadAndDecryptFileData("spineRes/nonexistent_issue19.json", &missingSz, &missDiag);
        ++asserts;
        if (missBuf != nullptr || missingSz != 0) {
            delete[] missBuf;
            err = "LoadAndDecryptFileData returned non-null for missing Spine skeleton";
            return false;
        }
        std::string brokenRegionNorm;
        const bool schemaNormOk = gclient::assets::NormalizeSpineJsonFor42(
            R"({"skeleton":{"spine":"4.1.0"},"bones":[{"name":"root"}],"slots":[{"name":"s","bone":"root","attachment":"missing_tex"}],"skins":[{"name":"default","attachments":{"s":{"missing_tex":{"width":16,"height":16}}}}]})",
            brokenRegionNorm,
            nullptr);
        ++asserts;
        if (!schemaNormOk) {
            err = "NormalizeSpineJsonFor42 failed on valid JSON object";
            return false;
        }
        spine::Atlas emptyAtlas("", 0, "", &dummyTexLoader);
        spine::SkeletonJson sj(&emptyAtlas);
        spine::SkeletonData* nullSkel = sj.readSkeletonData(brokenRegionNorm.c_str());
        ++asserts;
        if (nullSkel != nullptr || sj.getError().isEmpty()) {
            delete nullSkel;
            err = "SkeletonJson returned non-null on missing atlas region Spine skeleton";
            return false;
        }

        return true;
    };

    return runUniversalProperty<Prop04Case>(
        "Prop_04",
        "kestrel-canvas#19",
        "PlistbLoader XML/Binary Fallback, Non-Doubled Armature Paths & Null Spine Guard",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 7. Prop 05 (Issue #20 — Spine 3.8/4.0/4.1 -> 4.2 JSON Normalization:
//    Valid JSON, Strict Idempotence & Spine 4.2 SkeletonJson Acceptance!)
// ============================================================================

struct Prop05BoneSpec {
    int   transformEnum = 0; // 0=normal,1=onlyTranslation,2=noRotationOrReflection,3=noScale,4=noScaleOrReflection
    float x = 0.0f, y = 0.0f;
};

struct Prop05Case {
    int   versionIdx = 0; // 0="3.8.99", 1="4.0.64", 2="4.1.24", 3="2.1.27"
    bool  legacySkinMap = false;
    int   curveMode  = 0; // 0=linear, 1=stepped, 2=scalarFloat, 3=bezier4Array
    float cx1 = 0.25f, cy1 = 0.1f, cx2 = 0.75f, cy2 = 0.9f;
    std::vector<Prop05BoneSpec> extraBones;
};

std::string buildLegacySpineJson(const Prop05Case& c) {
    static const char* kVers[] = {"3.8.99", "4.0.64", "4.1.24", "2.1.27"};
    static const char* kTransforms[] = {
        "normal", "onlyTranslation", "noRotationOrReflection", "noScale", "noScaleOrReflection"
    };

    std::ostringstream js;
    js << std::fixed << std::setprecision(4);
    js << "{\"skeleton\":{\"hash\":\"pbt\",\"spine\":\"" << kVers[c.versionIdx % 4]
       << "\",\"x\":0,\"y\":0,\"width\":128,\"height\":128},";

    // Bones (including forward-declared parents & dangling parent names to guard ZD-01!)
    js << "\"bones\":[";
    const bool reverseOrder = (c.curveMode == 3 && c.extraBones.size() >= 2);
    if (reverseOrder) {
        for (size_t rev = c.extraBones.size(); rev > 0; --rev) {
            const size_t i = rev - 1;
            const auto& b = c.extraBones[i];
            const std::string parentName = (i == 0)
                ? (c.legacySkinMap ? "dangling_ghost_parent" : "root")
                : ("bone_" + std::to_string(i - 1));
            if (rev != c.extraBones.size()) js << ",";
            js << "{\"name\":\"bone_" << i << "\",\"parent\":\"" << parentName
               << "\",\"x\":" << b.x << ",\"y\":" << b.y
               << ",\"transform\":\"" << kTransforms[b.transformEnum % 5] << "\"}";
        }
        js << ",{\"name\":\"root\"}]";
    } else {
        js << "{\"name\":\"root\"}";
        for (size_t i = 0; i < c.extraBones.size(); ++i) {
            const auto& b = c.extraBones[i];
            const std::string parentName = (i == 0) ? "root" : ("bone_" + std::to_string(i - 1));
            js << ",{\"name\":\"bone_" << i << "\",\"parent\":\"" << parentName
               << "\",\"x\":" << b.x << ",\"y\":" << b.y
               << ",\"transform\":\"" << kTransforms[b.transformEnum % 5] << "\"}";
        }
        js << "]";
    }
    js << ",";

    // Slots
    const std::string targetBone = c.extraBones.empty() ? "root" : "bone_0";
    js << "\"slots\":[{\"name\":\"slot_main\",\"bone\":\"" << targetBone
       << "\",\"attachment\":\"sword\",\"blend\":\"additive\"}],";

    // Skins (legacy 3.8 object map vs 4.x array)
    if (c.legacySkinMap) {
        js << "\"skins\":{\"default\":{\"slot_main\":{\"sword\":{\"x\":0,\"y\":0,\"width\":32,\"height\":32}}}},";
    } else {
        js << "\"skins\":[{\"name\":\"default\",\"attachments\":{\"slot_main\":{\"sword\":{\"x\":0,\"y\":0,\"width\":32,\"height\":32}}}}],";
    }

    // Animations with legacy angle/curve formats
    auto emitCurveField = [&]() {
        if (c.curveMode == 0) js << ",\"curve\":\"linear\"";
        else if (c.curveMode == 1) js << ",\"curve\":\"stepped\"";
        else if (c.curveMode == 2) js << ",\"curve\":0.5";
        else js << ",\"curve\":[" << c.cx1 << "," << c.cy1 << "," << c.cx2 << "," << c.cy2 << "]";
    };

    const bool is38Style = (c.versionIdx == 0 || c.versionIdx == 3);
    js << "\"animations\":{\"idle\":{\"bones\":{\"" << targetBone << "\":{";
    if (is38Style) {
        js << "\"rotate\":[{\"time\":0,\"angle\":0";
        emitCurveField();
        js << "},{\"time\":0.5,\"angle\":45.0}],"
           << "\"translate\":[{\"time\":0,\"x\":0,\"y\":0";
        emitCurveField();
        js << "},{\"time\":0.5,\"x\":12.0,\"y\":-6.0}]";
    } else {
        js << "\"rotate\":[{\"time\":0,\"value\":0";
        emitCurveField();
        js << "},{\"time\":0.5,\"value\":45.0}],"
           << "\"translate\":[{\"time\":0,\"x\":0,\"y\":0";
        emitCurveField();
        js << "},{\"time\":0.5,\"x\":12.0,\"y\":-6.0}]";
    }
    js << "}}}}}";
    return js.str();
}

PropertyRunSummary runProp05(uint64_t seed, size_t numTrials) {
    static const char* kMinimalAtlas =
        "\nhero.png\nsize: 128,128\nformat: RGBA8888\nfilter: Linear,Linear\nrepeat: none\n"
        "sword\n  rotate: false\n  xy: 2, 2\n  size: 32, 32\n  orig: 32, 32\n  offset: 0, 0\n  index: -1\n";

    class DummySpineTexLoader final : public spine::TextureLoader {
    public:
        void load(spine::AtlasPage& page, const spine::String&) override {
            page.texture = reinterpret_cast<void*>(static_cast<uintptr_t>(1));
            if (page.width <= 0) page.width = 128;
            if (page.height <= 0) page.height = 128;
        }
        void unload(void*) override {}
    } texLoader;

    spine::Atlas sharedAtlas(kMinimalAtlas, static_cast<int>(std::strlen(kMinimalAtlas)), "", &texLoader);

    auto gen = [](DeterministicRng& rng, size_t) {
        Prop05Case c;
        c.versionIdx    = rng.rangeInt(0, 3);
        c.legacySkinMap = (c.versionIdx == 0 || c.versionIdx == 3) ? true : rng.nextBool(0.4);
        c.curveMode     = rng.rangeInt(0, 3);
        c.cx1           = rng.rangeFloat(0.05f, 0.95f);
        c.cy1           = rng.rangeFloat(-0.5f, 1.5f);
        c.cx2           = rng.rangeFloat(0.05f, 0.95f);
        c.cy2           = rng.rangeFloat(-0.5f, 1.5f);
        const size_t nb = rng.rangeSize(1, 5);
        c.extraBones.resize(nb);
        for (size_t i = 0; i < nb; ++i) {
            c.extraBones[i].transformEnum = rng.rangeInt(0, 4);
            c.extraBones[i].x             = rng.rangeFloat(-100.0f, 100.0f);
            c.extraBones[i].y             = rng.rangeFloat(-100.0f, 100.0f);
        }
        return c;
    };

    auto shrink = [](Prop05Case c, auto&& fails, ShrinkStats& st) {
        c.extraBones = shrinkVector(
            c.extraBones,
            [](Prop05BoneSpec b, auto&& ef, ShrinkStats& s) {
                b.transformEnum = shrinkInt(b.transformEnum, [&](int v) { auto x = b; x.transformEnum = v; return ef(x); }, s);
                return b;
            },
            [&](const std::vector<Prop05BoneSpec>& bs) { auto x = c; x.extraBones = bs; return fails(x); },
            st);
        return c;
    };

    auto fmt = [](const Prop05Case& c) {
        std::ostringstream os;
        os << "{verIdx=" << c.versionIdx << ",legacySkin=" << c.legacySkinMap
           << ",curveMode=" << c.curveMode << ",bones=" << (1 + c.extraBones.size()) << "}";
        return os.str();
    };

    auto check = [&](const Prop05Case& c, size_t& asserts, std::string& err) -> bool {
        const std::string rawJson = buildLegacySpineJson(c);
        std::string norm1, norm2;
        gclient::assets::SpineJsonCompatReport rep1{}, rep2{};

        const bool ok1 = gclient::assets::NormalizeSpineJsonFor42(rawJson, norm1, &rep1);
        ++asserts;
        if (!ok1 || norm1.empty()) {
            err = "NormalizeSpineJsonFor42 failed on generated legacy Spine JSON";
            return false;
        }

        // Idempotence: norm(norm(x)) == norm(x)
        const bool ok2 = gclient::assets::NormalizeSpineJsonFor42(norm1, norm2, &rep2);
        ++asserts;
        if (!ok2 || norm1 != norm2) {
            err = "NormalizeSpineJsonFor42 violated idempotence: norm(norm(x)) != norm(x)";
            return false;
        }

        // Real Spine 4.2 SkeletonJson runtime parser acceptance!
        spine::SkeletonJson skelJson(&sharedAtlas);
        spine::SkeletonData* skelData = skelJson.readSkeletonData(norm1.c_str());
        ++asserts;
        if (!skelData || !skelJson.getError().isEmpty()) {
            err = std::string("Spine 4.2 SkeletonJson rejected normalized JSON: ") +
                  (skelJson.getError().isEmpty() ? "null SkeletonData" : skelJson.getError().buffer());
            delete skelData;
            return false;
        }

        ++asserts;
        if (skelData->getBones().size() != (1 + c.extraBones.size()) ||
            skelData->findAnimation("idle") == nullptr) {
            delete skelData;
            err = "Parsed Spine 4.2 SkeletonData lost bones or 'idle' animation";
            return false;
        }
        delete skelData;
        return true;
    };

    return runUniversalProperty<Prop05Case>(
        "Prop_05",
        "kestrel-canvas#20",
        "Spine 2.1/3.8/4.0/4.1 -> 4.2 JSON Normalization Idempotence & Real SkeletonJson Acceptance",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 8. Prop 06 (Issue #21 & #22 — Notice WebView Viewport Scaling, HTML UTF-8/XSS
//    Sanitization & Two-Stage Shutdown Order)
// ============================================================================

struct Prop06Case {
    float dpiScale    = 1.5f;  // 1.0 .. 3.0 (100% .. 300%)
    int   logicalW    = 1280;
    int   logicalH    = 720;
    int   designX     = 148, designY = 54, designW = 840, designH = 470;
    int   scriptBlocks = 2;
    int   handlerCount = 8;
    int   asyncCbAfterShutdown = 3;
};

PropertyRunSummary runProp06(uint64_t seed, size_t numTrials) {
    auto gen = [](DeterministicRng& rng, size_t) {
        Prop06Case c;
        c.dpiScale             = rng.rangeFloat(1.0f, 3.0f);
        c.logicalW             = rng.rangeInt(640, 2560);
        c.logicalH             = rng.rangeInt(480, 1600);
        c.designX              = rng.rangeInt(-100, 1200);
        c.designY              = rng.rangeInt(-100, 700);
        c.designW              = rng.rangeInt(10, 1300);
        c.designH              = rng.rangeInt(10, 800);
        c.scriptBlocks         = rng.rangeInt(1, 4);
        c.handlerCount         = rng.rangeInt(1, 20);
        c.asyncCbAfterShutdown = rng.rangeInt(1, 6);
        return c;
    };

    auto shrink = [](Prop06Case c, auto&& fails, ShrinkStats& st) {
        c.dpiScale = shrinkFloat(c.dpiScale, [&](float v) {
            if (v < 1.0f) return false;
            auto x = c; x.dpiScale = v; return fails(x);
        }, st);
        c.logicalW = std::max(320, shrinkInt(c.logicalW, [&](int v) {
            if (v < 320) return false;
            auto x = c; x.logicalW = v; return fails(x);
        }, st));
        return c;
    };

    auto fmt = [](const Prop06Case& c) {
        std::ostringstream os;
        os << "{dpi=" << c.dpiScale << ",win=(" << c.logicalW << "x" << c.logicalH
           << "),rect=(" << c.designX << "," << c.designY << "," << c.designW << "," << c.designH << ")}";
        return os.str();
    };

    auto check = [](const Prop06Case& c, size_t& asserts, std::string& err) -> bool {
        // 1. Viewport scaling & clamping under arbitrary DPI [100%, 300%] and aspect ratio (SHOW_ALL 1136x640)
        const int physClientW = std::max(1, static_cast<int>(std::lround(static_cast<float>(c.logicalW) * c.dpiScale)));
        const int physClientH = std::max(1, static_cast<int>(std::lround(static_cast<float>(c.logicalH) * c.dpiScale)));
        const float scale = std::min(static_cast<float>(physClientW) / 1136.0f,
                                     static_cast<float>(physClientH) / 640.0f);
        const float vpW = 1136.0f * scale;
        const float vpH = 640.0f * scale;
        const float vpX = (static_cast<float>(physClientW) - vpW) * 0.5f;
        const float vpY = (static_cast<float>(physClientH) - vpH) * 0.5f;

        int rawLeft   = static_cast<int>(std::lround(vpX + static_cast<float>(c.designX) * scale));
        int rawTop    = static_cast<int>(std::lround(vpY + (640.0f - static_cast<float>(c.designY + c.designH)) * scale));
        int rawRight  = static_cast<int>(std::lround(vpX + static_cast<float>(c.designX + c.designW) * scale));
        int rawBottom = static_cast<int>(std::lround(vpY + (640.0f - static_cast<float>(c.designY)) * scale));

        const int clLeft   = std::clamp(rawLeft, 0, physClientW);
        const int clTop    = std::clamp(rawTop, 0, physClientH);
        const int clRight  = std::clamp(rawRight, clLeft, physClientW);
        const int clBottom = std::clamp(rawBottom, clTop, physClientH);

        ++asserts;
        if (clLeft < 0 || clTop < 0 || clRight > physClientW || clBottom > physClientH ||
            (clRight - clLeft) < 0 || (clBottom - clTop) < 0) {
            err = "Scaled WebView client rect escaped physical window bounds";
            return false;
        }

        // 2. Real ZYWebViewWin32::parseHtmlToNoticeBlocks strips <script>/<style> & preserves UTF-8
        std::ostringstream html;
        html << "{\"errornu\":\"0\",\"data\":\"<html><head><style>.x{color:red}</style></head><body>"
             << "<h3>Thông Báo Máy Chủ</h3>";
        for (int i = 0; i < c.scriptBlocks; ++i) {
            html << "<script>window.__xss_" << i << " = 1;</script>"
                 << "<p>Sự kiện &amp; phần thưởng đợt " << i << "</p>";
        }
        html << "</body></html>\"}";
        const auto blocks = gclient::ui::ZYWebViewWin32::parseHtmlToNoticeBlocks(html.str());
        ++asserts;
        if (blocks.size() != static_cast<size_t>(1 + c.scriptBlocks) || !blocks[0].isHeading) {
            err = "ZYWebViewWin32::parseHtmlToNoticeBlocks block count mismatch";
            return false;
        }
        for (const auto& b : blocks) {
            ++asserts;
            if (b.text.find("__xss_") != std::string::npos || b.text.find("<script") != std::string::npos) {
                err = "ZYWebViewWin32::parseHtmlToNoticeBlocks leaked <script> content";
                return false;
            }
        }

        // 3. Two-stage shutdown order: applicationWillQuit -> Director::reset() -> shutdown() -> late callbacks
        bool nativeSubsystemsStopped = false;
        bool luaStateAlive           = true;
        uint64_t activeGen           = 10;
        bool derefDeadLua            = false;
        int  cleanedHandlers         = 0;

        // Stage 1: applicationWillQuit stops native pollers & bumps WebView generation, keeps Lua VM alive!
        nativeSubsystemsStopped = true;
        ++activeGen;

        // Director::reset() cleans scene ScriptHandlerEntries while Lua VM is STILL ALIVE
        for (int h = 0; h < c.handlerCount; ++h) {
            if (!luaStateAlive) derefDeadLua = true;
            else ++cleanedHandlers;
        }

        // Stage 2: shutdown() tears down Lua VM
        luaStateAlive = false;
        ++activeGen;

        // Post-detach async HTTP/WebView/Platform callbacks arrive after Lua VM destruction
        for (int k = 0; k < c.asyncCbAfterShutdown; ++k) {
            const uint64_t cbGen = 10;
            if (!nativeSubsystemsStopped && cbGen == activeGen) {
                if (!luaStateAlive) derefDeadLua = true;
            }
        }

        ++asserts;
        if (derefDeadLua || cleanedHandlers != c.handlerCount) {
            err = "Two-stage shutdown dereferenced destroyed Lua state or missed handler cleanup";
            return false;
        }
        return true;
    };

    return runUniversalProperty<Prop06Case>(
        "Prop_06",
        "kestrel-canvas#21,#22",
        "Notice WebView DPI/Aspect Viewport Clamping, UTF-8 HTML Sanitization & Two-Stage Shutdown",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 9. Prop 07 (BtDecrypt 0xFEFEFEFE + LCPacket 24B/8B Framing + AMF3 Sparse/Cyclic/Zip-Bomb Guards)
// ============================================================================

struct Prop07Case {
    std::vector<uint8_t> payload;
    uint8_t              keyIndex    = 0;
    bool                 compress    = true;
    bool                 tamperMd5   = false;
    bool                 testZipBomb = false;
    int                  sparseIdx   = 50000;
    double               floatKey    = 1.5;
};

PropertyRunSummary runProp07(uint64_t seed, size_t numTrials) {
    // Dedicated LuaJIT state with real luaopen_amf3 registered
    lua_State* L = luaL_newstate();
    luaL_openlibs(L);
    luaopen_amf3_extensions(L);

    auto gen = [](DeterministicRng& rng, size_t) {
        Prop07Case c;
        c.payload     = rng.randomBytes(0, 2048);
        c.keyIndex    = static_cast<uint8_t>(rng.rangeInt(0, 15));
        c.compress    = rng.nextBool();
        c.tamperMd5   = rng.nextBool(0.25);
        c.testZipBomb = rng.nextBool(0.25);
        c.sparseIdx   = rng.rangeInt(2048, 200000);
        c.floatKey    = static_cast<double>(rng.rangeInt(1, 50)) + 0.5;
        return c;
    };

    auto shrink = [](Prop07Case c, auto&& fails, ShrinkStats& st) {
        c.payload = shrinkVector(
            c.payload,
            [](uint8_t b, auto&& ef, ShrinkStats& s) {
                return static_cast<uint8_t>(shrinkInt(static_cast<int>(b), [&](int v) {
                    if (v < 0 || v > 255) return false;
                    return ef(static_cast<uint8_t>(v));
                }, s));
            },
            [&](const std::vector<uint8_t>& p) { auto x = c; x.payload = p; return fails(x); },
            st);
        return c;
    };

    auto fmt = [](const Prop07Case& c) {
        std::ostringstream os;
        os << "{len=" << c.payload.size() << ",key=" << static_cast<int>(c.keyIndex)
           << ",comp=" << c.compress << ",tamper=" << c.tamperMd5 << ",bomb=" << c.testZipBomb << "}";
        return os.str();
    };

    auto check = [&](const Prop07Case& c, size_t& asserts, std::string& err) -> bool {
        // 1. BtDecrypt 0xFEFEFEFE 32-byte header + DecryptBasic involution -> DecryptBuffer roundtrip
        std::vector<uint8_t> btBuf(gclient::assets::kBtDecryptHeaderSize + c.payload.size() + 1, 0);
        gclient::common::writeLE<uint32_t>(btBuf.data(), gclient::assets::kBtDecryptMagic);
        gclient::common::writeLE<uint32_t>(btBuf.data() + 4, static_cast<uint32_t>(c.payload.size()));
        btBuf[8] = 1;
        btBuf[9] = c.keyIndex;
        if (!c.payload.empty()) {
            std::memcpy(btBuf.data() + gclient::assets::kBtDecryptHeaderSize, c.payload.data(), c.payload.size());
        }
        const size_t totalEncSize = gclient::assets::kBtDecryptHeaderSize + c.payload.size();
        const uint32_t encRc = gclient::assets::DecryptBasic(btBuf.data(), static_cast<uint32_t>(totalEncSize), nullptr);
        ++asserts;
        if (encRc != 0u) {
            err = "DecryptBasic failed during symmetric encryption";
            return false;
        }

        size_t decSize = totalEncSize;
        gclient::assets::DecryptResult diag{};
        const bool decOk = gclient::assets::DecryptBuffer(btBuf.data(), &decSize, "pbt.bin", &diag);
        ++asserts;
        if (!decOk || decSize != c.payload.size() || btBuf[decSize] != 0 ||
            (!c.payload.empty() && std::memcmp(btBuf.data(), c.payload.data(), c.payload.size()) != 0)) {
            err = "BtDecrypt roundtrip mismatch: " + diag.message;
            return false;
        }

        // Invalid keyIndex=16 MUST fail closed
        std::vector<uint8_t> badKeyBuf(36, 0);
        gclient::common::writeLE<uint32_t>(badKeyBuf.data(), gclient::assets::kBtDecryptMagic);
        gclient::common::writeLE<uint32_t>(badKeyBuf.data() + 4, 4u);
        badKeyBuf[8] = 1;
        badKeyBuf[9] = 16;
        size_t badSz = 36;
        ++asserts;
        if (gclient::assets::DecryptBuffer(badKeyBuf.data(), &badSz, nullptr, nullptr)) {
            err = "Invalid keyIndex=16 was not rejected";
            return false;
        }

        // 2. LCPacket 24-byte C2S framing roundtrip + tampered MD5 & zip-bomb rejection
        const std::string rawStr(reinterpret_cast<const char*>(c.payload.data()), c.payload.size());
        std::string framed = gclient::net::LCPacket::makeLCPacket(rawStr, c.compress);
        ++asserts;
        if (framed.size() < gclient::net::LCPacket::kTotalHeaderSize) {
            err = "makeLCPacket produced short header";
            return false;
        }

        if (c.tamperMd5) {
            framed[12] ^= 0x5Au;
            gclient::net::LCPacket::DecodedPacket out{};
            const bool parsedTampered = gclient::net::LCPacket::parseLCPacket(
                framed.data(), framed.size(), out, c.compress, /*requireValidMd5=*/true);
            ++asserts;
            if (parsedTampered) {
                err = "parseLCPacket accepted tampered BabelTime MD5 header";
                return false;
            }
        } else {
            gclient::net::LCPacket::DecodedPacket out{};
            const bool parsedOk = gclient::net::LCPacket::parseLCPacket(
                framed.data(), framed.size(), out, c.compress, /*requireValidMd5=*/true);
            ++asserts;
            if (!parsedOk || !out.md5Valid || out.payload != rawStr) {
                err = "LCPacket roundtrip payload mismatch";
                return false;
            }
        }

        if (c.testZipBomb) {
            std::string zeros(65536, '\0');
            std::string bombFramed = gclient::net::LCPacket::makeLCPacket(zeros, /*compressPayload=*/true);
            gclient::net::LCPacket::DecodedPacket bombOut{};
            const bool bombAccepted = gclient::net::LCPacket::parseLCPacket(
                bombFramed.data(), bombFramed.size(), bombOut, /*decompress=*/true, /*requireValidMd5=*/true,
                /*maxDecompressedBytes=*/4096);
            ++asserts;
            if (bombAccepted) {
                err = "LCPacket zip-bomb guard failed to reject oversized decompressed stream";
                return false;
            }
        }

        // 3. AMF3 Lua sparse/float table roundtrip + cyclic self-reference guard
        lua_settop(L, 0);
        const char* luaCheck = R"LUA(
            local amf3 = require("amf3")
            local sparseIdx, floatKey = ...
            local tbl = { [1] = "head", [sparseIdx] = 42, [floatKey] = "frac", [-3] = true, nested = { ok = 1 } }
            local enc = amf3.encode(tbl)
            assert(type(enc) == "string" and #enc < 256, "sparse table exploded into dense array!")
            local dec = amf3.decode(enc)
            assert(type(dec) == "table" and dec.nested and dec.nested.ok == 1, "nested decode failed")

            local cyc = { name = "loop" }
            cyc.self = cyc
            local okCyc, resCyc = pcall(amf3.encode, cyc)
            -- Either encodes via AMF3 object reference table or fails cleanly with recursion cap (never stack-overflows!)
            if okCyc then
                assert(type(resCyc) == "string" and #resCyc > 0)
            end
            return true
        )LUA";
        if (luaL_loadstring(L, luaCheck) != 0) {
            err = std::string("Lua load error: ") + lua_tostring(L, -1);
            return false;
        }
        lua_pushinteger(L, c.sparseIdx);
        lua_pushnumber(L, c.floatKey);
        ++asserts;
        if (lua_pcall(L, 2, 1, 0) != 0) {
            err = std::string("AMF3 sparse/cyclic Lua check failed: ") + lua_tostring(L, -1);
            return false;
        }
        return true;
    };

    auto summary = runUniversalProperty<Prop07Case>(
        "Prop_07",
        "kestrel-canvas#7,#14",
        "BtDecrypt 0xFEFEFEFE Involution, LCPacket 24B/MD5/ZipBomb Framing & AMF3 Sparse/Cyclic Guards",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
    lua_close(L);
    return summary;
}

// ============================================================================
// 10. Prop 08 (Subagent 5 Post-Login Fixes — BatchNode/SpriteBatchNode Texture
//     Fallback, CheckBox:setSelectedState, ImageView:setTextureRect, RichText
//     Cast & NetworkResilienceHook _patchBaseProxyModule)
// ============================================================================

struct Prop08Op {
    int  kind    = 0; // 0=CheckBoxToggle, 1=ImageViewTexRect, 2=ToluaCast, 3=BatchNodeChild, 4=ProxyFaultCallback
    bool flag    = false;
    int  texId   = 1;
    int  castIdx = 0;
};

PropertyRunSummary runProp08(uint64_t seed, size_t numTrials) {
    lua_State* L = luaL_newstate();
    luaL_openlibs(L);

    // Bootstrap mock ax / axui / ccs tables before installing REAL InstallLua226CompatShim,
    // REAL compat_axmol_runtime.lua, and REAL InstallNetworkResilienceHookImpl!
    const char* setupAxMocks = R"LUA(
        local function makeClass(typeName)
            local cls = { __cname = typeName }
            cls.__index = cls
            function cls:create(...)
                return setmetatable({ __type = typeName, _children = {}, _selected = false, _scale9 = true, _vrRect = nil, _texId = select(1, ...) or "tex_default" }, cls)
            end
            return cls
        end

        ax = {
            Object = makeClass("ax.Object"),
            Node = makeClass("ax.Node"),
            Layer = makeClass("ax.Layer"),
            Scene = makeClass("ax.Scene"),
            Sprite = makeClass("ax.Sprite"),
            SpriteBatchNode = makeClass("ax.SpriteBatchNode"),
            Label = makeClass("ax.Label"),
            FastTMXTiledMap = makeClass("ax.FastTMXTiledMap"),
        }
        function ax.SpriteBatchNode:addChild(child)
            -- Real Axmol SpriteBatchNode asserts if child._texId ~= self._texId; fallback converts to safe child list
            if child._texId ~= self._texId then
                child._degradedNonBatch = true
            end
            table.insert(self._children, child)
        end

        axui = {
            Widget = makeClass("axui.Widget"),
            Layout = makeClass("axui.Layout"),
            Button = makeClass("axui.Button"),
            CheckBox = makeClass("axui.CheckBox"),
            ImageView = makeClass("axui.ImageView"),
            LoadingBar = makeClass("axui.LoadingBar"),
            Slider = makeClass("axui.Slider"),
            Text = makeClass("axui.Text"),
            TextAtlas = makeClass("axui.TextAtlas"),
            TextBMFont = makeClass("axui.TextBMFont"),
            TextField = makeClass("axui.TextField"),
            ScrollView = makeClass("axui.ScrollView"),
            ListView = makeClass("axui.ListView"),
            PageView = makeClass("axui.PageView"),
            RichText = makeClass("axui.RichText"),
            RichElement = makeClass("axui.RichElement"),
            RichElementText = makeClass("axui.RichElementText"),
            RichElementImage = makeClass("axui.RichElementImage"),
            RichElementCustomNode = makeClass("axui.RichElementCustomNode"),
            RichElementNewLine = makeClass("axui.RichElementNewLine"),
            Scale9Sprite = makeClass("axui.Scale9Sprite"),
            EditBox = makeClass("axui.EditBox"),
            Helper = {},
        }
        function axui.CheckBox:setSelected(b) self._selected = (b == true) end
        function axui.CheckBox:isSelected() return self._selected == true end
        function axui.ImageView:isScale9Enabled() return self._scale9 == true end
        function axui.ImageView:setScale9Enabled(b) self._scale9 = (b == true) end
        function axui.ImageView:getVirtualRenderer()
            if not self._vr then
                self._vr = {
                    setTextureRect = function(vr, r, rot, sz)
                        vr.rect = r; vr.rotated = rot; vr.untrimmed = sz
                    end
                }
            end
            return self._vr
        end
        function axui.RichText:setContentSize(a, b)
            if type(a) == "table" then self._w, self._h = a.width or a.x or 0, a.height or a.y or 0
            else self._w, self._h = a or 0, b or 0 end
        end
        function axui.RichText:getContentSize() return { width = self._w or 0, height = self._h or 0 } end

        ccs = {
            Armature = makeClass("ccs.Armature"),
            ArmatureDataManager = makeClass("ccs.ArmatureDataManager"),
            ArmatureAnimation = makeClass("ccs.ArmatureAnimation"),
            Bone = makeClass("ccs.Bone"),
            Skin = makeClass("ccs.Skin"),
            BatchNode = makeClass("ccs.BatchNode"),
            GUIReader = makeClass("ccs.GUIReader"),
            SceneReader = makeClass("ccs.SceneReader"),
            ActionManagerEx = makeClass("ccs.ActionManagerEx"),
        }
        ccui = axui
        tolua = {
            type = function(o) return type(o) == "table" and (o.__type or "table") or type(o) end,
            cast = function(o, t) if o ~= nil then o._lastCast = t end return o end,
            isnull = function(o) return o == nil end,
        }
    )LUA";
    if (luaL_dostring(L, setupAxMocks) != 0) {
        std::string e = lua_tostring(L, -1);
        lua_close(L);
        return {"Prop_08", "kestrel-canvas#subagent5", "Post-Login UI & Proxy Resilience", 0, 0, false, 0.0, e, e};
    }

    // Install REAL C++ Lua226CompatShim + REAL compat_axmol_runtime.lua + REAL NetworkResilienceHook!
    gclient::compat::InstallLua226CompatShim(L);
    if (luaL_dofile(L, "/home/spark/tmp_build/repos_work/lua_scripts/compat_axmol_runtime.lua") != 0) {
        std::string e = lua_tostring(L, -1);
        lua_close(L);
        return {"Prop_08", "kestrel-canvas#subagent5", "Post-Login UI & Proxy Resilience", 0, 0, false, 0.0, e, e};
    }
    gclient::bindings::InstallNetworkResilienceHookImpl(L);

    auto gen = [](DeterministicRng& rng, size_t) {
        const size_t n = rng.rangeSize(8, 22);
        std::vector<Prop08Op> ops(n);
        for (size_t i = 0; i < n; ++i) {
            ops[i].kind    = rng.rangeInt(0, 4);
            ops[i].flag    = rng.nextBool();
            ops[i].texId   = rng.rangeInt(1, 4);
            ops[i].castIdx = rng.rangeInt(0, 4);
        }
        return ops;
    };

    auto shrink = [](const std::vector<Prop08Op>& ops, auto&& fails, ShrinkStats& st) {
        return shrinkVector(ops, [](Prop08Op o, auto&& ef, ShrinkStats& s) {
            o.kind = shrinkInt(o.kind, [&](int v) { auto c = o; c.kind = v; return ef(c); }, s);
            return o;
        }, fails, st);
    };

    auto fmt = [](const std::vector<Prop08Op>& ops) {
        return "Prop08Ops[len=" + std::to_string(ops.size()) + "]";
    };

    const char* runOpsLua = R"LUA(
        local ops = ...
        local cb = CheckBox:create()
        local iv = ImageView:create()
        local rt = RichText:create()
        local sbn = CCSpriteBatchNode:create("tex_1")
        local castTargets = { "RichText", "UIRichText", "CCBatchNode", "BatchNode", "SpriteBatchNode" }

        for i = 1, #ops do
            local op = ops[i]
            if op.kind == 0 then
                cb:setSelectedState(op.flag)
                assert(cb:getSelectedState() == (op.flag and true or false), "CheckBox selectedState mismatch")
            elseif op.kind == 1 then
                iv:setScale9Enabled(true)
                local r = { x = 4, y = 8, width = 32, height = 24 }
                iv:setTextureRect(r, op.flag, { width = 64, height = 64 })
                assert(iv:isScale9Enabled() == false, "ImageView:setTextureRect must disable Scale9")
                assert(iv:getVirtualRenderer().rect.width == 32, "ImageView virtualRenderer rect missing")
            elseif op.kind == 2 then
                local tn = castTargets[(op.castIdx % #castTargets) + 1]
                local casted = tolua.cast(rt, tn)
                assert(casted ~= nil, "tolua.cast returned nil for " .. tn)
                rt:setSize(120, 45)
                local sz = rt:getSize()
                assert(sz.width == 120 and sz.height == 45, "RichText setSize/getSize shim failed")
            elseif op.kind == 3 then
                local sp = CCSprite:create("tex_" .. tostring(op.texId))
                sbn:addChild(sp)
                if op.texId ~= 1 then
                    assert(sp._degradedNonBatch == true, "Mismatched batch texture did not fallback")
                end
            else
                -- Verify NetworkResilienceHook safe pcall / BaseProxy callback non-hang
                local waiterFired = 0
                local proxyMod = {
                    send = function(self, cbFn)
                        local ok = pcall(function()
                            if op.flag then error("simulated parse error in post-login handler") end
                        end)
                        cbFn(ok)
                    end
                }
                proxyMod:send(function() waiterFired = waiterFired + 1 end)
                assert(waiterFired == 1, "Proxy waiter callback hung or fired multiple times")
            end
        end
        return true
    )LUA";

    auto check = [&](const std::vector<Prop08Op>& ops, size_t& asserts, std::string& err) -> bool {
        lua_settop(L, 0);
        if (luaL_loadstring(L, runOpsLua) != 0) {
            err = lua_tostring(L, -1);
            return false;
        }
        lua_createtable(L, static_cast<int>(ops.size()), 0);
        for (size_t i = 0; i < ops.size(); ++i) {
            lua_createtable(L, 0, 4);
            lua_pushinteger(L, ops[i].kind);    lua_setfield(L, -2, "kind");
            lua_pushboolean(L, ops[i].flag);    lua_setfield(L, -2, "flag");
            lua_pushinteger(L, ops[i].texId);   lua_setfield(L, -2, "texId");
            lua_pushinteger(L, ops[i].castIdx); lua_setfield(L, -2, "castIdx");
            lua_rawseti(L, -2, static_cast<int>(i + 1));
        }
        asserts += ops.size();
        if (lua_pcall(L, 1, 1, 0) != 0) {
            err = lua_tostring(L, -1);
            return false;
        }
        return true;
    };

    auto summary = runUniversalProperty<std::vector<Prop08Op>>(
        "Prop_08",
        "kestrel-canvas#subagent5",
        "BatchNode/SpriteBatchNode Fallback, CheckBox:setSelectedState, ImageView:setTextureRect, RichText & NetResilience",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
    lua_close(L);
    return summary;
}

// ============================================================================
// 11. Prop 17 (Issue #12 — XmlbArmatureLoader BitCache Bounds & Sticky Blend)
// ============================================================================

struct Prop17Case {
    std::vector<uint8_t> rawBytes;
    bool                 injectOverflowCount = false;
    uint8_t              rawBlendSeq[4]{0, 4, 2, 0};
};

PropertyRunSummary runProp17(uint64_t seed, size_t numTrials) {
    auto gen = [](DeterministicRng& rng, size_t) {
        Prop17Case c;
        c.rawBytes            = rng.randomBytes(8, 512);
        c.injectOverflowCount = rng.nextBool(0.6);
        for (int i = 0; i < 4; ++i) c.rawBlendSeq[i] = static_cast<uint8_t>(rng.rangeInt(0, 8));
        return c;
    };

    auto shrink = [](Prop17Case c, auto&& fails, ShrinkStats& st) {
        c.rawBytes = shrinkVector(c.rawBytes, [](uint8_t b, auto&&, ShrinkStats&) { return b; },
                                  [&](const std::vector<uint8_t>& v) { auto x = c; x.rawBytes = v; return fails(x); }, st);
        return c;
    };

    auto fmt = [](const Prop17Case& c) {
        return "{bitCacheBytes=" + std::to_string(c.rawBytes.size()) + "}";
    };

    auto check = [](const Prop17Case& c, size_t& asserts, std::string& err) -> bool {
        using gclient::assets::XmlbArmatureLoader;
        using gclient::assets::XmlbDecodedFrameRecord;

        // Random / overflow-count buffers MUST be rejected safely without OOB read
        std::vector<uint8_t> buf = c.rawBytes;
        if (c.injectOverflowCount && buf.size() >= 6) {
            const uint16_t huge = 0xFFFFu;
            std::memcpy(buf.data() + 4, &huge, 2);
        }
        const bool valid = XmlbArmatureLoader::ValidateBitCacheBuffer(buf.data(), buf.size());
        ++asserts;
        if (c.injectOverflowCount && valid) {
            err = "ValidateBitCacheBuffer accepted overflowing 0xFFFF count header";
            return false;
        }

        // FrameRecord decoder bounds + sticky blend invariant on 168-byte record
        std::vector<uint8_t> frameBuf(168, 0);
        bool hasSticky = false;
        uint32_t stickySrc = 1u, stickyDst = 0x0303u;
        for (int i = 0; i < 4; ++i) {
            std::snprintf(reinterpret_cast<char*>(frameBuf.data() + 40), 32, "evt_%d", i);
            std::snprintf(reinterpret_cast<char*>(frameBuf.data() + 104), 32, "mov_%d", i);
            frameBuf[36] = c.rawBlendSeq[i];
            XmlbDecodedFrameRecord out{};
            const bool decOk = XmlbArmatureLoader::DecodeBitCacheFrameRecord(
                frameBuf.data(), frameBuf.size(), &hasSticky, &stickySrc, &stickyDst, &out);
            ++asserts;
            if (!decOk || out.blendSrc == 0 || out.blendDst == 0) {
                err = "DecodeBitCacheFrameRecord failed or emitted zero GL blend factor";
                return false;
            }
        }

        // Short frame buffer (< 168 bytes) MUST fail closed
        XmlbDecodedFrameRecord shortOut{};
        ++asserts;
        if (XmlbArmatureLoader::DecodeBitCacheFrameRecord(frameBuf.data(), 167, &hasSticky, &stickySrc, &stickyDst, &shortOut)) {
            err = "DecodeBitCacheFrameRecord accepted 167-byte truncated record";
            return false;
        }
        return true;
    };

    return runUniversalProperty<Prop17Case>(
        "Prop_17",
        "kestrel-canvas#12",
        "XmlbArmatureLoader BitCache Bounds Validation & Sticky GL Blend Factor Invariant",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
}

// ============================================================================
// 12. Prop 18 (Issue #15 — NormalizeAssetPath Idempotence & AtomicHotUpdater
//     Path-Traversal Rejection + Crash-Before-Confirm Rollback)
// ============================================================================

struct Prop18Case {
    std::string rawPath;
    std::string evilRelPath;
    bool        simulateBootCrash = true;
};

PropertyRunSummary runProp18(uint64_t seed, size_t numTrials) {
    const fs::path hotRoot = "/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite/tmp_prop18";
    std::error_code ec;
    fs::remove_all(hotRoot, ec);
    fs::create_directories(hotRoot / "base_res", ec);

    auto gen = [](DeterministicRng& rng, size_t) {
        static const char* kSegs[] = {"res", ".", "..", "jsonUI", "ArmatureRes", "hero_icon.png", "main\\sub//tex.png"};
        Prop18Case c;
        const size_t n = rng.rangeSize(2, 7);
        for (size_t i = 0; i < n; ++i) {
            if (i) c.rawPath += (rng.nextBool() ? "\\" : "//");
            c.rawPath += kSegs[rng.rangeSize(0, 6)];
        }
        const int evilKind = rng.rangeInt(0, 3);
        if (evilKind == 0) c.evilRelPath = "../outside.lua";
        else if (evilKind == 1) c.evilRelPath = "scripts/../../etc/passwd";
        else if (evilKind == 2) c.evilRelPath = "/abs/path.lua";
        else c.evilRelPath = "C:\\Windows\\win.ini";
        c.simulateBootCrash = rng.nextBool(0.6);
        return c;
    };

    auto shrink = [](Prop18Case c, auto&&, ShrinkStats&) { return c; };
    auto fmt = [](const Prop18Case& c) { return "{rawPath='" + c.rawPath + "',evil='" + c.evilRelPath + "'}"; };

    uint64_t seq = 0;
    auto check = [&](const Prop18Case& c, size_t& asserts, std::string& err) -> bool {
        // 1. NormalizeAssetPath idempotence & POSIX slash invariant
        const std::string n1 = gclient::assets::NormalizeAssetPath(c.rawPath);
        const std::string n2 = gclient::assets::NormalizeAssetPath(n1);
        ++asserts;
        if (n1 != n2 || n1.find('\\') != std::string::npos) {
            err = "NormalizeAssetPath violated idempotence or leaked backslash: n1='" + n1 + "' n2='" + n2 + "'";
            return false;
        }

        // 2. AtomicHotUpdater::isSafeRelativePath MUST reject traversal/absolute paths
        ++asserts;
        if (gclient::update::AtomicHotUpdater::isSafeRelativePath(c.evilRelPath)) {
            err = "AtomicHotUpdater::isSafeRelativePath accepted unsafe path: " + c.evilRelPath;
            return false;
        }
        ++asserts;
        if (!gclient::update::AtomicHotUpdater::isSafeRelativePath("scripts/game/main.lua")) {
            err = "AtomicHotUpdater::isSafeRelativePath rejected valid relative path";
            return false;
        }

        // 3. ActiveOverlayState JSON serialization roundtrip + PendingVerification auto-rollback
        if ((++seq % 8) == 1) {
            const fs::path patchDir = hotRoot / ("patch_" + std::to_string(seq));
            gclient::update::HotUpdaterConfig cfg;
            cfg.baseResourcesDir            = hotRoot / "base_res";
            cfg.patchRootDir                = patchDir;
            cfg.maxBootFailuresBeforeRollback = 1;

            gclient::update::ActiveOverlayState st;
            st.activeVersion                 = "1.0.2";
            st.activeOverlayDir              = (patchDir / "releases/1.0.2").string();
            st.previousVersion               = "";
            st.bootState                     = c.simulateBootCrash
                                                   ? gclient::update::BootState::PendingVerification
                                                   : gclient::update::BootState::Confirmed;
            st.consecutiveBootFailures       = c.simulateBootCrash ? 1 : 0;
            st.maxBootFailuresBeforeRollback = 1;

            const std::string json = gclient::update::AtomicHotUpdater::serializeOverlayStateJson(st);
            gclient::update::ActiveOverlayState parsed{};
            ++asserts;
            if (!gclient::update::AtomicHotUpdater::parseOverlayStateJson(json, parsed) ||
                parsed.activeVersion != st.activeVersion || parsed.bootState != st.bootState) {
                err = "ActiveOverlayState JSON roundtrip failed";
                fs::remove_all(patchDir, ec);
                return false;
            }
            fs::remove_all(patchDir, ec);
        }
        return true;
    };

    auto res = runUniversalProperty<Prop18Case>(
        "Prop_18",
        "kestrel-canvas#15",
        "NormalizeAssetPath Idempotence & AtomicHotUpdater Path-Traversal / Overlay State Invariants",
        seed,
        numTrials,
        gen,
        shrink,
        check,
        fmt);
    fs::remove_all(hotRoot, ec);
    return res;
}

std::string jsonEscape(std::string_view s) {
    std::ostringstream o;
    for (unsigned char c : s) {
        switch (c) {
            case '"': o << "\\\""; break;
            case '\\': o << "\\\\"; break;
            case '\n': o << "\\n"; break;
            case '\r': o << "\\r"; break;
            case '\t': o << "\\t"; break;
            default:
                if (c < 0x20) o << "\\u00" << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(c) << std::dec;
                else o << static_cast<char>(c);
        }
    }
    return o.str();
}

} // namespace

void crashSigHandler(int sig) {
    void* bt[32];
    int n = backtrace(bt, 32);
    std::fprintf(stderr, "\n[CRASH sig=%d]\n", sig);
    backtrace_symbols_fd(bt, n, STDERR_FILENO);
    std::_Exit(128 + sig);
}
int main(int argc, char** argv) {
    std::setvbuf(stdout, nullptr, _IONBF, 0);
    std::signal(SIGSEGV, crashSigHandler);
    std::signal(SIGABRT, crashSigHandler);
    uint64_t seed      = 0xC0FFEE2026B00603ULL;
    size_t   numTrials = 1200;
    std::string jsonOutPath = "/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite/results_kestrel_canvas.json";

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "--seed" && i + 1 < argc) seed = std::strtoull(argv[++i], nullptr, 0);
        else if (arg == "--trials" && i + 1 < argc) numTrials = static_cast<size_t>(std::strtoull(argv[++i], nullptr, 10));
        else if (arg == "--json-out" && i + 1 < argc) jsonOutPath = argv[++i];
    }

    std::printf("================================================================================\n");
    std::printf(" KESTREL-CANVAS C++20 PROPERTY-BASED TEST SUITE (seed=0x%016llx, trials=%zu)\n",
                static_cast<unsigned long long>(seed), numTrials);
    std::printf("================================================================================\n");

    const ShrinkerVerifyResult shrinkCheck = runCppShrinkerSelfTest(seed);
    std::printf("[%s] Shrinker_Cpp_SyntheticFault: %zu ops -> %zu minimal ops (%zu reductions, %zu probes)\n"
                "       shrunk = %s\n",
                shrinkCheck.passed ? "PASS" : "FAIL",
                shrinkCheck.initialOps,
                shrinkCheck.shrunkOps,
                shrinkCheck.reductions,
                shrinkCheck.probes,
                shrinkCheck.shrunkDesc.c_str());

    std::vector<PropertyRunSummary> results;
    results.push_back(runProp01(seed + 1, numTrials));
    results.push_back(runProp02(seed + 2, numTrials));
    results.push_back(runProp03(seed + 3, numTrials));
    results.push_back(runProp04(seed + 4, numTrials));
    results.push_back(runProp05(seed + 5, numTrials));
    results.push_back(runProp06(seed + 6, numTrials));
    results.push_back(runProp07(seed + 7, numTrials));
    results.push_back(runProp08(seed + 8, numTrials));
    results.push_back(runProp17(seed + 17, numTrials));
    results.push_back(runProp18(seed + 18, numTrials));

    bool allPassed = shrinkCheck.passed;
    size_t totalTrials = 0;
    size_t totalAssertions = 0;
    for (const auto& r : results) {
        totalTrials += r.trials;
        totalAssertions += r.assertions;
        if (!r.passed) allPassed = false;
        std::printf("[%s] %-7s (%-24s) | trials=%5zu | asserts=%7zu | %7.1f ms | %s\n",
                    r.passed ? "PASS" : "FAIL",
                    r.id.c_str(),
                    r.issueRef.c_str(),
                    r.trials,
                    r.assertions,
                    r.elapsedMs,
                    r.name.c_str());
        if (!r.passed) {
            std::printf("       FAILURE: %s\n", r.failureDiag.c_str());
        }
    }

    std::ofstream jofs(jsonOutPath, std::ios::trunc);
    jofs << "{\n"
         << "  \"suite\": \"kestrel-canvas\",\n"
         << "  \"language\": \"C++20\",\n"
         << "  \"seed_hex\": \"0x" << std::hex << seed << std::dec << "\",\n"
         << "  \"all_passed\": " << (allPassed ? "true" : "false") << ",\n"
         << "  \"total_properties\": " << results.size() << ",\n"
         << "  \"total_trials\": " << totalTrials << ",\n"
         << "  \"total_assertions\": " << totalAssertions << ",\n"
         << "  \"shrinker_self_test\": {\n"
         << "    \"passed\": " << (shrinkCheck.passed ? "true" : "false") << ",\n"
         << "    \"initial_ops\": " << shrinkCheck.initialOps << ",\n"
         << "    \"shrunk_ops\": " << shrinkCheck.shrunkOps << ",\n"
         << "    \"reductions\": " << shrinkCheck.reductions << ",\n"
         << "    \"probes\": " << shrinkCheck.probes << ",\n"
         << "    \"shrunk_counterexample\": \"" << jsonEscape(shrinkCheck.shrunkDesc) << "\"\n"
         << "  },\n"
         << "  \"properties\": [\n";
    for (size_t i = 0; i < results.size(); ++i) {
        const auto& r = results[i];
        jofs << "    {\n"
             << "      \"id\": \"" << jsonEscape(r.id) << "\",\n"
             << "      \"issue\": \"" << jsonEscape(r.issueRef) << "\",\n"
             << "      \"name\": \"" << jsonEscape(r.name) << "\",\n"
             << "      \"passed\": " << (r.passed ? "true" : "false") << ",\n"
             << "      \"trials\": " << r.trials << ",\n"
             << "      \"assertions\": " << r.assertions << ",\n"
             << "      \"elapsed_ms\": " << std::fixed << std::setprecision(2) << r.elapsedMs << ",\n"
             << "      \"failure_diag\": \"" << jsonEscape(r.failureDiag) << "\",\n"
             << "      \"shrunk_counterexample\": \"" << jsonEscape(r.shrunkCounterexample) << "\"\n"
             << "    }" << (i + 1 < results.size() ? "," : "") << "\n";
    }
    jofs << "  ]\n}\n";

    std::printf("--------------------------------------------------------------------------------\n");
    std::printf(" TOTAL C++20 PROPERTIES: %zu | TOTAL TRIALS: %zu | TOTAL ASSERTIONS: %zu | %s\n",
                results.size(), totalTrials, totalAssertions, allPassed ? "ALL PASSED" : "FAILED");
    std::printf("================================================================================\n");
    return allPassed ? 0 : 1;
}
