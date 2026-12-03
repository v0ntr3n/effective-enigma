#include "net/Amf3WireCodec.h"

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using namespace gclient::amf3;

static std::string toHex(const std::string& bytes) {
    std::ostringstream oss;
    oss << std::hex << std::setfill('0');
    for (unsigned char b : bytes) {
        oss << std::setw(2) << static_cast<int>(b);
    }
    return oss.str();
}

static std::string fromHex(const std::string& hex) {
    std::string out;
    out.reserve(hex.size() / 2);
    for (size_t i = 0; i + 1 < hex.size(); i += 2) {
        unsigned int byte = 0;
        std::sscanf(hex.substr(i, 2).c_str(), "%02x", &byte);
        out.push_back(static_cast<char>(byte));
    }
    return out;
}

static std::string jsonEscape(const std::string& s) {
    std::ostringstream oss;
    for (unsigned char c : s) {
        switch (c) {
            case '"': oss << "\\\""; break;
            case '\\': oss << "\\\\"; break;
            case '\n': oss << "\\n"; break;
            case '\r': oss << "\\r"; break;
            case '\t': oss << "\\t"; break;
            default:
                if (c < 0x20 || c >= 0x7f) {
                    char buf[8];
                    std::snprintf(buf, sizeof(buf), "\\u%04x", static_cast<int>(c));
                    oss << buf;
                } else {
                    oss << static_cast<char>(c);
                }
        }
    }
    return oss.str();
}

static std::string describeValue(const Amf3Value& v) {
    std::ostringstream oss;
    switch (v.kind) {
        case Amf3Value::Kind::Undefined: return "{\"kind\":\"Undefined\"}";
        case Amf3Value::Kind::Null:      return "{\"kind\":\"Null\"}";
        case Amf3Value::Kind::Bool:      return v.boolVal ? "{\"kind\":\"Bool\",\"val\":true}" : "{\"kind\":\"Bool\",\"val\":false}";
        case Amf3Value::Kind::Int:       oss << "{\"kind\":\"Int\",\"val\":" << v.intVal << "}"; return oss.str();
        case Amf3Value::Kind::Double: {
            if (std::isnan(v.doubleVal)) return "{\"kind\":\"Double\",\"val\":\"NaN\"}";
            if (std::isinf(v.doubleVal)) return v.doubleVal > 0 ? "{\"kind\":\"Double\",\"val\":\"Inf\"}" : "{\"kind\":\"Double\",\"val\":\"-Inf\"}";
            const bool negZero = (v.doubleVal == 0.0 && std::signbit(v.doubleVal));
            oss << std::setprecision(17) << "{\"kind\":\"Double\",\"val\":" << v.doubleVal << ",\"neg_zero\":" << (negZero ? "true" : "false") << "}";
            return oss.str();
        }
        case Amf3Value::Kind::String:
            oss << "{\"kind\":\"String\",\"hex\":\"" << toHex(v.strVal) << "\",\"str\":\"" << jsonEscape(v.strVal) << "\"}";
            return oss.str();
        case Amf3Value::Kind::Array: {
            oss << "{\"kind\":\"Array\",\"dense_len\":" << v.dense.size() << ",\"dense\":[";
            for (size_t i = 0; i < v.dense.size(); ++i) {
                if (i) oss << ",";
                oss << describeValue(v.dense[i]);
            }
            oss << "],\"fields\":{";
            bool first = true;
            for (const auto& [k, fv] : v.fields) {
                if (!first) oss << ",";
                first = false;
                oss << "\"" << jsonEscape(k) << "\":" << describeValue(fv);
            }
            oss << "}}";
            return oss.str();
        }
        case Amf3Value::Kind::Map: {
            oss << "{\"kind\":\"Map\",\"fields\":{";
            bool first = true;
            for (const auto& [k, fv] : v.fields) {
                if (!first) oss << ",";
                first = false;
                oss << "\"" << jsonEscape(k) << "\":" << describeValue(fv);
            }
            oss << "}}";
            return oss.str();
        }
    }
    return "{\"kind\":\"Unknown\"}";
}

struct WireProbe {
    std::string name;
    std::string hex;
};

int main() {
    std::vector<WireProbe> probes = {
        {"int_min_minus_1", "05c1b0000001000000"},
        {"int_min",         "04c0808000"},
        {"minus_1",         "04ffffffff"},
        {"neg_zero",        "058000000000000000"},
        {"zero",            "0400"},
        {"int_max",         "04bfffffff"},
        {"int_max_plus_1",  "0541b0000000000000"},
        {"i32_max",         "0541dfffffffc00000"},
        {"max_safe_int",    "05433fffffffffffff"},
        {"two_pow_53",      "054340000000000000"},
        {"empty_array",     "090101"},
        {"empty_object",    "0a0b0101"},
        {"dense_123",       "090701040104020403"},
        {"zero_idx_obj",    "0a0b010330042a01"},
        {"assoc_arr_zero_dense", "0901036b06037601"},
        {"mixed_arr_k_and_1", "0903036b06037601060361"},
        {"collide_str1_and_dense1", "0903033106077374720106076e756d"},
        {"externalizable_obj", "0a0701042a"},
        {"sealed_obj_with_trait_ref", "0905010a1307466f6f036104010a010402"},
        {"shared_obj_ref_array", "0905010a0b0103780409010a02"},
        {"self_cyclic_array", "0903010900"},
        {"date_val",        "08014279ef8239400000"},
        {"xmldoc_val",      "070b3c782f3e"},
        {"xml_val",         "0b0b3c782f3e"},
        {"bytearray_val",   "0c0900ff0102"},
    };

    std::cout << "{\n  \"wire_probes\": [\n";
    for (size_t i = 0; i < probes.size(); ++i) {
        const auto& p = probes[i];
        std::string raw = fromHex(p.hex);
        std::cout << "    {\"name\":\"" << jsonEscape(p.name) << "\",\"input_hex\":\"" << p.hex << "\",";
        try {
            Amf3Decoder dec(raw);
            Amf3Value v = dec.decode();
            Amf3Encoder enc;
            std::string re = enc.encode(v);
            std::cout << "\"ok\":true,\"eof\":" << (dec.eof() ? "true" : "false")
                      << ",\"val\":" << describeValue(v)
                      << ",\"get_1\":" << (v.get("1") ? describeValue(*v.get("1")) : "null")
                      << ",\"reencoded_hex\":\"" << toHex(re) << "\"}";
        } catch (const std::exception& ex) {
            std::cout << "\"ok\":false,\"error\":\"" << jsonEscape(ex.what()) << "\"}";
        }
        std::cout << (i + 1 < probes.size() ? ",\n" : "\n");
    }

    Amf3Value negZero = Amf3Value::makeDouble(-0.0);
    Amf3Encoder enc;
    std::string negZeroHex = toHex(enc.encode(negZero));
    Amf3Value sub = Amf3Value::makeMap({{"k", Amf3Value::makeInt(7)}});
    Amf3Value twoMaps = Amf3Value::makeArray({sub, sub});
    std::string twoMapsHex = toHex(enc.encode(twoMaps));
    std::cout << "  ],\n  \"encoder_neg_zero_hex\": \"" << negZeroHex << "\",\n"
              << "  \"encoder_two_identical_maps_hex\": \"" << twoMapsHex << "\"\n}\n";
    return 0;
}
