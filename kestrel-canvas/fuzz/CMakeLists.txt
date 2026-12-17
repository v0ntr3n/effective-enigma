cmake_minimum_required(VERSION 3.25)

# ==============================================================================
# Kestrel-Canvas Codec Fuzz Targets (linked against pure C++ kestrel_codec_core)
#
# Built when -DKESTREL_BUILD_FUZZERS=ON (works with -DKESTREL_CODEC_CORE_ONLY=ON
# without requiring Axmol or OpenGL).
#
# With Clang (Linux/macOS/Windows clang-cl):
#   Links libFuzzer + ASan + UBSan (-fsanitize=fuzzer,address,undefined).
# With MSVC / GCC (or -DKESTREL_FUZZ_STANDALONE_DRIVER=ON):
#   Compiles a lightweight standalone corpus runner calling LLVMFuzzerTestOneInput
#   so fuzz harnesses can be smoke-tested under CTest on any host toolchain.
# ==============================================================================

option(KESTREL_FUZZ_STANDALONE_DRIVER
    "Use standalone corpus main() driver instead of Clang -fsanitize=fuzzer"
    OFF)

set(_KESTREL_USE_LIBFUZZER OFF)
if(NOT KESTREL_FUZZ_STANDALONE_DRIVER AND CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    set(_KESTREL_USE_LIBFUZZER ON)
endif()

set(_KESTREL_FUZZ_TARGETS
    fuzz_bt_decrypt
    fuzz_pb_gui
    fuzz_plistb
    fuzz_xmlb_armature
    fuzz_spine_json
    fuzz_bcdec
)

foreach(_target IN LISTS _KESTREL_FUZZ_TARGETS)
    set(_srcs "${CMAKE_CURRENT_SOURCE_DIR}/${_target}.cpp")
    if(NOT _KESTREL_USE_LIBFUZZER)
        list(APPEND _srcs "${CMAKE_CURRENT_SOURCE_DIR}/fuzz_standalone_main.cpp")
    endif()

    add_executable(${_target} ${_srcs})
    target_link_libraries(${_target} PRIVATE kestrel_codec_core)
    target_compile_definitions(${_target} PRIVATE GCLIENT_STANDALONE_BUILD=1)
    set_target_properties(${_target} PROPERTIES
        CXX_STANDARD 20
        CXX_STANDARD_REQUIRED ON
        CXX_EXTENSIONS OFF
    )

    if(_KESTREL_USE_LIBFUZZER)
        target_compile_options(${_target} PRIVATE
            -fsanitize=fuzzer,address,undefined
            -fno-omit-frame-pointer
            -g
        )
        target_link_options(${_target} PRIVATE
            -fsanitize=fuzzer,address,undefined
        )
    elseif(MSVC)
        target_compile_options(${_target} PRIVATE /W4)
    else()
        target_compile_options(${_target} PRIVATE -Wall -Wextra)
    endif()
endforeach()
