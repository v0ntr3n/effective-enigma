// Lightweight standalone runner for LLVMFuzzerTestOneInput when building
// fuzz targets without Clang's -fsanitize=fuzzer (e.g. MSVC/GCC CTest smoke).

#include <cstddef>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size);

int main(int argc, char** argv) {
    if (argc <= 1) {
        // Built-in smoke inputs: empty, short, and pseudo-random patterns
        const uint8_t empty[1] = {0};
        LLVMFuzzerTestOneInput(empty, 0);
        const uint8_t probe16[16] = {
            0xFE, 0xFE, 0xFE, 0xFE, 0x00, 0x00, 0x00, 0x00,
            0x00, 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06,
        };
        LLVMFuzzerTestOneInput(probe16, sizeof(probe16));
        std::vector<uint8_t> zeros(256, 0);
        LLVMFuzzerTestOneInput(zeros.data(), zeros.size());
        return 0;
    }

    for (int i = 1; i < argc; ++i) {
        std::ifstream ifs(argv[i], std::ios::binary);
        if (!ifs) {
            std::cerr << "[fuzz-smoke] failed to open: " << argv[i] << "\n";
            return 1;
        }
        std::vector<uint8_t> buf(
            (std::istreambuf_iterator<char>(ifs)),
            std::istreambuf_iterator<char>());
        LLVMFuzzerTestOneInput(buf.data(), buf.size());
    }
    return 0;
}
