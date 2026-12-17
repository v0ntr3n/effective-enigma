cmake_minimum_required(VERSION 3.25...4.1)

foreach(_pol IN ITEMS CMP0091 CMP0141 CMP0079)
    if(POLICY ${_pol})
        cmake_policy(SET ${_pol} NEW)
    endif()
endforeach()

# Enforce consistent dynamic CRT (/MD in Release, /MDd in Debug) across all CMake targets
# BEFORE project() creates compiler probes or subtargets.
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL" CACHE STRING
    "MSVC CRT selection (/MD for Release, /MDd for Debug)" FORCE)

# ==============================================================================
# 1. Pre-Project Axmol Engine & LuaJIT 2.1 x64 Configuration
# ==============================================================================
# APP_NAME MUST match the executable target name expected by ax_setup_app_config()
set(APP_NAME gclient)
set(_AX_LUA_PROJ TRUE)
set(_AX_USE_PREBUILT FALSE)

# Force 64-bit LuaJIT 2.1 instead of plainlua (Lua 5.4) so legacy Lua 5.1 game scripts
# (module(..., package.seeall), loadstring, setfenv, string.gfind) run unmodified on x64.
set(AX_USE_LUAJIT ON CACHE BOOL "Use 64-bit LuaJIT 2.1 instead of Lua 5.4" FORCE)

# Enable required Axmol extensions (axlua requires GUI, CocoStudio, Spine, and FairyGUI)
foreach(_ext_on IN ITEMS AX_EXT_HINT AX_ENABLE_EXT_LUA AX_ENABLE_EXT_GUI AX_ENABLE_EXT_COCOSTUDIO AX_ENABLE_EXT_SPINE AX_ENABLE_EXT_FAIRYGUI)
    set(${_ext_on} ON CACHE BOOL "Enable ${_ext_on}" FORCE)
endforeach()

# Disable optional heavy desktop extras not required by Kestrel Canvas
foreach(_ext_off IN ITEMS AX_ENABLE_EXT_IMGUI AX_ENABLE_EXT_INSPECTOR AX_ENABLE_MSEDGE_WEBVIEW2 AX_ENABLE_MFMEDIA AX_WITH_DOCTEST)
    set(${_ext_off} OFF CACHE BOOL "Disable ${_ext_off}" FORCE)
endforeach()

option(GCLIENT_CACHE_COMPILATION "Use embedded CodeView for compiler object caching" OFF)
option(GCLIENT_EXPERIMENT_PCH "Enable standard-library precompiled headers for faster C++ clean builds" ON)
option(GCLIENT_EXPERIMENT_UNITY "Benchmark application module unity compilation" OFF)
if(GCLIENT_CACHE_COMPILATION)
    set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT Embedded CACHE STRING "" FORCE)
endif()

project(${APP_NAME}
    VERSION 2.0.0
    DESCRIPTION "Kestrel Canvas x64 Port (Visual Studio 2022 + Axmol v2.11.5 LTS + LuaJIT 2.1)"
    LANGUAGES C CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

option(GCLIENT_ENFORCE_WIN64 "Require 64-bit x64 target on MSVC" ON)
option(GCLIENT_ENFORCE_MD_CRT "Reject static CRT triplets (-static) on Windows DLL builds" ON)
option(GCLIENT_ENABLE_LUAPROFILER "Register optional luaopen_luaprofiler binding" OFF)
option(GCLIENT_BUILD_TESTS "Build unit, LuaJIT 2.1 ABI, and regression test targets (CTest)" OFF)
option(GCLIENT_ENABLE_ASAN "Enable MSVC AddressSanitizer (/fsanitize=address) diagnostic build" OFF)
option(KESTREL_STRICT_QA "Enable Fail-Fast QA mode (disables SEH exception swallowing, fails fast on Lua/asset errors)" OFF)
option(KESTREL_STRICT_TEST_MODE "Alias for KESTREL_STRICT_QA (fail-fast QA/test mode, disables SEH swallowing)" OFF)
option(KESTREL_ENABLE_SANITIZERS "Enable ASan/UBSan instrumentation (MSVC /fsanitize=address; Clang/GCC -fsanitize=address,undefined)" OFF)
option(KESTREL_CODEC_CORE_ONLY "Build only pure C++ kestrel_codec_core (and optional fuzz targets) without Axmol/OpenGL" OFF)
option(KESTREL_BUILD_FUZZERS "Build libFuzzer targets in fuzz/ linked against kestrel_codec_core" OFF)
option(GCLIENT_SHIPPING_RELEASE "Enforce strict shipping Release hygiene (forbids ASan/Debug CRTs)" OFF)

set(_KESTREL_STRICT_QA_ACTIVE OFF)
if(KESTREL_STRICT_QA OR KESTREL_STRICT_TEST_MODE)
    set(_KESTREL_STRICT_QA_ACTIVE ON)
endif()

set(_KESTREL_SANITIZERS_ACTIVE OFF)
if(GCLIENT_ENABLE_ASAN OR KESTREL_ENABLE_SANITIZERS)
    set(_KESTREL_SANITIZERS_ACTIVE ON)
endif()

# When sanitizers are enabled with LuaJIT, route LuaJIT allocations through system malloc
# so ASan sees heap-use-after-free and buffer overflows across Lua/C++ boundaries.
if(_KESTREL_SANITIZERS_ACTIVE AND AX_USE_LUAJIT)
    set(LUAJIT_USE_SYSMALLOC ON CACHE BOOL "Route LuaJIT allocations through system malloc for ASan visibility" FORCE)
    add_compile_definitions(LUAJIT_USE_SYSMALLOC=1)
endif()

# Optional compile-time bootstrap defaults (overridden at runtime by CLI / KESTREL_* / COBALT_* env vars)
set(KESTREL_DEFAULT_MAPI_URL "" CACHE STRING "Optional default MAPI endpoint URL baked into AppConfig")
set(KESTREL_DEFAULT_GAME_HOST "" CACHE STRING "Optional default game relay/server host baked into AppConfig")
set(KESTREL_DEFAULT_GAME_PORT "0" CACHE STRING "Optional default game relay/server port baked into AppConfig")

if(WIN32 AND MSVC)
    if(GCLIENT_ENFORCE_WIN64 AND NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
        message(FATAL_ERROR
            "Kestrel Canvas (Axmol v2.11.5 port) targets 64-bit Windows (x64). "
            "Configure with '-G \"Visual Studio 17 2022\" -A x64'."
        )
    endif()
    if(GCLIENT_ENFORCE_MD_CRT AND DEFINED VCPKG_TARGET_TRIPLET AND VCPKG_TARGET_TRIPLET MATCHES "-static")
        message(FATAL_ERROR
            "VCPKG_TARGET_TRIPLET='${VCPKG_TARGET_TRIPLET}' uses static CRT (/MT). "
            "Use dynamic /MD x64-windows packages."
        )
    endif()
    if(GCLIENT_SHIPPING_RELEASE AND _KESTREL_SANITIZERS_ACTIVE)
        message(FATAL_ERROR "GCLIENT_ENABLE_ASAN / KESTREL_ENABLE_SANITIZERS must NOT be enabled when GCLIENT_SHIPPING_RELEASE=ON.")
    endif()
endif()

# ==============================================================================
# 1.5 Pure C++ Codec Core (`kestrel_codec_core`, zero Axmol/OpenGL dependencies)
# ==============================================================================
set(KESTREL_CODEC_CORE_SOURCES
    src/assets/BtDecryptHook.cpp
    src/assets/BtDecryptHook.h
    src/assets/KestrelAssetPak.h
    src/assets/KestrelScriptVFS.h
    src/assets/KestrelTmAliasTable.h
    src/assets/PbGuiLoader.cpp
    src/assets/PbGuiLoader.h
    src/assets/PlistbLoader.cpp
    src/assets/PlistbLoader.h
    src/assets/SpineJsonCompat.cpp
    src/assets/SpineJsonCompat.h
    src/assets/XmlbArmatureLoader.cpp
    src/assets/XmlbArmatureLoader.h
    src/assets/bcdec.h
    src/common/KestrelBinaryReader.h
    src/common/KestrelCrypto.h
    src/common/KestrelHttp.h
    src/common/KestrelJson.h
    src/common/KestrelPerfPolicy.h
    src/common/KestrelUtf8.h
)

# Macro/implementation TUs that MUST NEVER be merged into a CMake unity batch
set_source_files_properties(
    src/assets/BtDecryptHook.cpp
    src/compat/Axmol226Compat.cpp
    src/compat/Lua226CompatShim.cpp
    src/diagnostics/CrashAndTelemetry.cpp
    PROPERTIES SKIP_UNITY_BUILD_INCLUSION TRUE
)

function(kestrel_define_codec_core_target)
    if(TARGET kestrel_codec_core)
        return()
    endif()
    add_library(kestrel_codec_core STATIC ${KESTREL_CODEC_CORE_SOURCES})
    target_compile_features(kestrel_codec_core PUBLIC cxx_std_20)
    target_include_directories(kestrel_codec_core PUBLIC
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/common"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/assets"
    )
    target_compile_definitions(kestrel_codec_core PUBLIC
        GCLIENT_STANDALONE_BUILD=1
        $<$<BOOL:${_KESTREL_STRICT_QA_ACTIVE}>:KESTREL_STRICT_QA=1;KESTREL_STRICT_TEST_MODE=1>
        $<$<PLATFORM_ID:Windows>:WIN32_LEAN_AND_MEAN;NOMINMAX;UNICODE;_UNICODE;_CRT_SECURE_NO_WARNINGS>
    )
    if(TARGET gclient_proto)
        target_link_libraries(kestrel_codec_core PUBLIC gclient_proto)
        target_compile_definitions(kestrel_codec_core PUBLIC
            GCLIENT_CODEC_WITH_PROTOBUF=1
            GCLIENT_XMLB_WITH_PROTOBUF=1
        )
    endif()
    if(TARGET ZLIB::ZLIB)
        target_link_libraries(kestrel_codec_core PUBLIC ZLIB::ZLIB)
    endif()
    if(GCLIENT_ZSTD_TARGET)
        target_link_libraries(kestrel_codec_core PUBLIC ${GCLIENT_ZSTD_TARGET})
        target_compile_definitions(kestrel_codec_core PUBLIC GCLIENT_ENABLE_ZSTD=1)
    endif()
    if(MSVC)
        target_compile_options(kestrel_codec_core PRIVATE /W4 /utf-8 /EHsc /permissive- /Zc:__cplusplus /Zc:char8_t-)
        if(_KESTREL_SANITIZERS_ACTIVE)
            target_compile_options(kestrel_codec_core PUBLIC /fsanitize=address)
            target_compile_definitions(kestrel_codec_core PUBLIC
                _DISABLE_VECTOR_ANNOTATION=1
                _DISABLE_STRING_ANNOTATION=1
            )
        endif()
    else()
        target_compile_options(kestrel_codec_core PRIVATE -Wall -Wextra -fno-char8_t)
        if(_KESTREL_SANITIZERS_ACTIVE)
            target_compile_options(kestrel_codec_core PUBLIC
                -fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all
            )
            target_link_options(kestrel_codec_core PUBLIC -fsanitize=address,undefined)
        endif()
    endif()
    if(GCLIENT_EXPERIMENT_UNITY)
        set_target_properties(kestrel_codec_core PROPERTIES UNITY_BUILD ON UNITY_BUILD_BATCH_SIZE 8)
    endif()
endfunction()

if(KESTREL_CODEC_CORE_ONLY)
    find_package(ZLIB QUIET)
    find_package(Protobuf QUIET)
    if(Protobuf_FOUND AND TARGET protobuf::libprotobuf)
        set(GCLIENT_PROTO_DIR "${CMAKE_CURRENT_SOURCE_DIR}/proto")
        set(GCLIENT_PROTO_GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated/proto")
        file(MAKE_DIRECTORY "${GCLIENT_PROTO_GEN_DIR}")
        if(TARGET protobuf::protoc)
            set(_KESTREL_CODEC_PROTOC $<TARGET_FILE:protobuf::protoc>)
        elseif(DEFINED Protobuf_PROTOC_EXECUTABLE AND EXISTS "${Protobuf_PROTOC_EXECUTABLE}")
            set(_KESTREL_CODEC_PROTOC "${Protobuf_PROTOC_EXECUTABLE}")
        endif()
        if(_KESTREL_CODEC_PROTOC)
            set(_KESTREL_CODEC_PROTO_SRCS "")
            set(_KESTREL_CODEC_PROTO_HDRS "")
            foreach(proto_file IN ITEMS "${GCLIENT_PROTO_DIR}/CSGUI.proto" "${GCLIENT_PROTO_DIR}/CSScene.proto" "${GCLIENT_PROTO_DIR}/db.proto")
                get_filename_component(proto_name "${proto_file}" NAME_WE)
                set(gen_cc "${GCLIENT_PROTO_GEN_DIR}/${proto_name}.pb.cc")
                set(gen_h  "${GCLIENT_PROTO_GEN_DIR}/${proto_name}.pb.h")
                add_custom_command(
                    OUTPUT "${gen_cc}" "${gen_h}"
                    COMMAND "${_KESTREL_CODEC_PROTOC}" "--cpp_out=${GCLIENT_PROTO_GEN_DIR}" "-I${GCLIENT_PROTO_DIR}" "${proto_file}"
                    DEPENDS "${proto_file}"
                    VERBATIM
                )
                list(APPEND _KESTREL_CODEC_PROTO_SRCS "${gen_cc}")
                list(APPEND _KESTREL_CODEC_PROTO_HDRS "${gen_h}")
            endforeach()
            add_library(gclient_proto STATIC ${_KESTREL_CODEC_PROTO_SRCS} ${_KESTREL_CODEC_PROTO_HDRS})
            target_include_directories(gclient_proto SYSTEM PUBLIC "${GCLIENT_PROTO_GEN_DIR}")
            target_link_libraries(gclient_proto PUBLIC protobuf::libprotobuf)
        endif()
    endif()
    kestrel_define_codec_core_target()
    if(KESTREL_BUILD_FUZZERS AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/fuzz/CMakeLists.txt")
        add_subdirectory(fuzz)
    endif()
    return()
endif()

# ==============================================================================
# 2. Locate & Add Axmol Engine v2.11.5 LTS
# ==============================================================================
if(DEFINED GCLIENT_AXMOL_ROOT AND NOT GCLIENT_AXMOL_ROOT STREQUAL "")
    set(_GCLIENT_AX_CANDIDATE "${GCLIENT_AXMOL_ROOT}")
elseif(DEFINED AX_ROOT AND NOT AX_ROOT STREQUAL "")
    set(_GCLIENT_AX_CANDIDATE "${AX_ROOT}")
elseif(DEFINED ENV{AX_ROOT} AND NOT "$ENV{AX_ROOT}" STREQUAL "")
    set(_GCLIENT_AX_CANDIDATE "$ENV{AX_ROOT}")
else()
    set(_GCLIENT_AX_CANDIDATE "${CMAKE_CURRENT_SOURCE_DIR}/external/axmol")
endif()

file(TO_CMAKE_PATH "${_GCLIENT_AX_CANDIDATE}" _AX_ROOT)
set(GCLIENT_AXMOL_ROOT "${_AX_ROOT}" CACHE PATH "Path to Axmol v2.11.5 source tree" FORCE)

if(NOT EXISTS "${_AX_ROOT}/core/axmol.h")
    message(FATAL_ERROR
        "Axmol v2.11.5 source tree not found at '${_AX_ROOT}'. "
        "Clone https://github.com/axmolengine/axmol.git --branch v2.11.5 into external/axmol "
        "or pass -DGCLIENT_AXMOL_ROOT=<path>."
    )
endif()

# Ensure ENV{AX_ROOT} is populated before AXBuildSet.cmake resolves $ENV{AX_ROOT}/tools/external/axslcc
set(ENV{AX_ROOT} "${_AX_ROOT}")

list(APPEND CMAKE_MODULE_PATH "${_AX_ROOT}/cmake/Modules/")
include(AXBuildSet)
if(GCLIENT_CACHE_COMPILATION AND MSVC)
    # AXBuildSet overrides this variable; set it again before engine targets.
    set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT Embedded)
endif()

add_subdirectory("${_AX_ROOT}/core" "${ENGINE_BINARY_PATH}/axmol/core")

# ==============================================================================
# 3. External Protobuf & SQLite3 (Resolved AFTER Axmol 3rdparty to avoid zlib clash)
# ==============================================================================
set(GCLIENT_VCPKG_INSTALLED_DIR "" CACHE PATH
    "Optional path to vcpkg installed/<triplet> (e.g. C:/vcpkg/installed/x64-windows) for Protobuf & SQLite3")

if(GCLIENT_VCPKG_INSTALLED_DIR AND EXISTS "${GCLIENT_VCPKG_INSTALLED_DIR}")
    file(TO_CMAKE_PATH "${GCLIENT_VCPKG_INSTALLED_DIR}" _gclient_vcpkg_dir)
    list(APPEND CMAKE_PREFIX_PATH "${_gclient_vcpkg_dir}")
endif()

find_package(Protobuf CONFIG QUIET)
if(NOT Protobuf_FOUND)
    find_package(Protobuf REQUIRED)
endif()

find_package(unofficial-sqlite3 CONFIG QUIET)
if(TARGET unofficial::sqlite3::sqlite3 AND NOT TARGET SQLite::SQLite3)
    add_library(SQLite::SQLite3 ALIAS unofficial::sqlite3::sqlite3)
elseif(NOT TARGET SQLite::SQLite3)
    find_package(SQLite3 REQUIRED)
endif()

# Optional Zstd for KPAK100 (BC7 .dds + Zstd) memory-mapped asset packs
find_package(zstd CONFIG QUIET)
set(GCLIENT_ZSTD_TARGET "")
if(TARGET zstd::libzstd_shared)
    set(GCLIENT_ZSTD_TARGET zstd::libzstd_shared)
elseif(TARGET zstd::libzstd_static)
    set(GCLIENT_ZSTD_TARGET zstd::libzstd_static)
else()
    find_path(GCLIENT_ZSTD_INCLUDE_DIR NAMES zstd.h)
    find_library(GCLIENT_ZSTD_LIBRARY NAMES zstd libzstd)
    if(GCLIENT_ZSTD_INCLUDE_DIR AND GCLIENT_ZSTD_LIBRARY)
        if(NOT TARGET gclient::zstd_system)
            add_library(gclient::zstd_system UNKNOWN IMPORTED)
            set_target_properties(gclient::zstd_system PROPERTIES
                IMPORTED_LOCATION "${GCLIENT_ZSTD_LIBRARY}"
                INTERFACE_INCLUDE_DIRECTORIES "${GCLIENT_ZSTD_INCLUDE_DIR}"
            )
        endif()
        set(GCLIENT_ZSTD_TARGET gclient::zstd_system)
    endif()
endif()

# Normalize CURL target alias onto Axmol's 3rdparty `curl` target
if(TARGET curl AND NOT TARGET CURL::libcurl)
    add_library(CURL::libcurl ALIAS curl)
elseif(NOT TARGET CURL::libcurl)
    find_package(CURL REQUIRED)
endif()

if(NOT TARGET OpenSSL::SSL)
    find_package(OpenSSL REQUIRED)
endif()
if(NOT TARGET ZLIB::ZLIB)
    find_package(ZLIB REQUIRED)
endif()

# Host protoc must match target protobuf; a Windows executable cannot run on Linux.
set(GCLIENT_HOST_PROTOC "" CACHE FILEPATH "Native host protoc for cross compilation")
if(GCLIENT_HOST_PROTOC)
    if(NOT EXISTS "${GCLIENT_HOST_PROTOC}")
        message(FATAL_ERROR "Host protoc does not exist: ${GCLIENT_HOST_PROTOC}")
    endif()
    set(GCLIENT_PROTOC_EXECUTABLE "${GCLIENT_HOST_PROTOC}")
elseif(CMAKE_CROSSCOMPILING)
    message(FATAL_ERROR "Cross builds require -DGCLIENT_HOST_PROTOC=<native protoc>")
elseif(TARGET protobuf::protoc)
    set(GCLIENT_PROTOC_EXECUTABLE $<TARGET_FILE:protobuf::protoc>)
elseif(DEFINED Protobuf_PROTOC_EXECUTABLE AND EXISTS "${Protobuf_PROTOC_EXECUTABLE}")
    set(GCLIENT_PROTOC_EXECUTABLE "${Protobuf_PROTOC_EXECUTABLE}")
else()
    find_program(GCLIENT_PROTOC_EXECUTABLE
        NAMES protoc
        HINTS "${GCLIENT_VCPKG_INSTALLED_DIR}/tools/protobuf"
        REQUIRED
    )
endif()

# ==============================================================================
# 4. Protobuf Code Generation (CSGUI.proto, CSScene.proto, db.proto)
# ==============================================================================
set(GCLIENT_PROTO_DIR "${CMAKE_CURRENT_SOURCE_DIR}/proto")
set(GCLIENT_PROTO_GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated/proto")
file(MAKE_DIRECTORY "${GCLIENT_PROTO_GEN_DIR}")

set(GCLIENT_PROTO_FILES
    "${GCLIENT_PROTO_DIR}/CSGUI.proto"
    "${GCLIENT_PROTO_DIR}/CSScene.proto"
    "${GCLIENT_PROTO_DIR}/db.proto"
)

set(GCLIENT_PROTO_SRCS "")
set(GCLIENT_PROTO_HDRS "")

foreach(proto_file IN LISTS GCLIENT_PROTO_FILES)
    get_filename_component(proto_name "${proto_file}" NAME_WE)
    set(gen_cc "${GCLIENT_PROTO_GEN_DIR}/${proto_name}.pb.cc")
    set(gen_h  "${GCLIENT_PROTO_GEN_DIR}/${proto_name}.pb.h")

    add_custom_command(
        OUTPUT "${gen_cc}" "${gen_h}"
        COMMAND "${GCLIENT_PROTOC_EXECUTABLE}"
            "--cpp_out=${GCLIENT_PROTO_GEN_DIR}"
            "-I${GCLIENT_PROTO_DIR}"
            "${proto_file}"
        DEPENDS "${proto_file}"
        COMMENT "Generating C++ protobuf sources from proto/${proto_name}.proto"
        VERBATIM
    )

    list(APPEND GCLIENT_PROTO_SRCS "${gen_cc}")
    list(APPEND GCLIENT_PROTO_HDRS "${gen_h}")
endforeach()

# Embedded CodeView enables sccache while retaining final linker PDB.
set(_GCLIENT_DEBUG_FLAG /Zi)
set(_GCLIENT_FS /FS)
set(_GCLIENT_MP /MP)
if(GCLIENT_CACHE_COMPILATION OR (CMAKE_CROSSCOMPILING AND CMAKE_CXX_COMPILER_ID STREQUAL "Clang"))
    set(_GCLIENT_DEBUG_FLAG /Z7)
    set(_GCLIENT_FS "")
    set(_GCLIENT_MP "")
endif()

add_library(gclient_proto STATIC ${GCLIENT_PROTO_SRCS} ${GCLIENT_PROTO_HDRS})
target_include_directories(gclient_proto SYSTEM PUBLIC "${GCLIENT_PROTO_GEN_DIR}")
target_link_libraries(gclient_proto PUBLIC protobuf::libprotobuf)
if(MSVC)
    target_compile_options(gclient_proto PRIVATE
        /W0 ${_GCLIENT_FS} /utf-8 /Zc:char8_t-
        "$<$<OR:$<CONFIG:Release>,$<CONFIG:RelWithDebInfo>>:${_GCLIENT_DEBUG_FLAG};/O2>"
    )
else()
    target_compile_options(gclient_proto PRIVATE -fno-char8_t -w)
endif()

# ==============================================================================
# 5. Common Axmol Interface, Shared `src/common` Headers & Compiler Settings
# ==============================================================================
set(GCLIENT_INCLUDE_DIRS
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/common"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/compat/include"
)
file(GLOB GCLIENT_COMMON_HEADERS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/common/*.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/common/*.hpp"
)

if(TARGET ${_AX_LUA_LIB} AND _AX_EXTENSION_LIBS)
    target_link_libraries(${_AX_LUA_LIB} ${_AX_EXTENSION_LIBS})
endif()

add_library(gclient_axmol_interface INTERFACE)
target_include_directories(gclient_axmol_interface INTERFACE ${GCLIENT_INCLUDE_DIRS})
target_include_directories(gclient_axmol_interface SYSTEM INTERFACE
    "${_AX_ROOT}"
    "${_AX_ROOT}/core"
    "${_AX_ROOT}/core/platform"
    "${_AX_ROOT}/extensions"
    "${_AX_ROOT}/extensions/GUI/src"
    "${_AX_ROOT}/extensions/cocostudio/src"
    "${_AX_ROOT}/extensions/spine/src"
    "${_AX_ROOT}/extensions/spine/runtime/include"
    "${_AX_ROOT}/extensions/scripting"
    "${_AX_ROOT}/extensions/scripting/lua-bindings/manual"
    "${_AX_ROOT}/3rdparty"
    "${_AX_ROOT}/3rdparty/glad/include"
    "${_AX_ROOT}/3rdparty/glfw/include"
    "${_AX_ROOT}/3rdparty/glfw/include/GLFW"
    "${_AX_ROOT}/3rdparty/fmt/include"
    "${_AX_ROOT}/3rdparty/robin-map/include"
    "${_AX_ROOT}/3rdparty/lua"
    "${_AX_ROOT}/3rdparty/lua/tolua"
    "${_AX_ROOT}/3rdparty/unzip"
    "${_AX_ROOT}/3rdparty/pugixml"
    "${_AX_ROOT}/3rdparty/simdjson"
    "${_AX_ROOT}/3rdparty/yasio"
)
target_link_libraries(gclient_axmol_interface INTERFACE
    ${_AX_CORE_LIB}
    ${_AX_LUA_LIB}
    ${_AX_EXTENSION_LIBS}
    luajit
    tolua
    lua-cjson
    unzip
    CURL::libcurl
    OpenSSL::SSL
    OpenSSL::Crypto
    ZLIB::ZLIB
)

# Compile the reusable engine and extension targets separately from the client.
add_custom_target(gclient_sdk DEPENDS ${_AX_CORE_LIB} ${_AX_LUA_LIB} ${_AX_EXTENSION_LIBS})

add_library(gclient_build_options INTERFACE)
target_compile_features(gclient_build_options INTERFACE cxx_std_20)
target_compile_definitions(gclient_build_options INTERFACE
    $<$<PLATFORM_ID:Windows>:WIN32 _WINDOWS WIN32_LEAN_AND_MEAN NOMINMAX UNICODE _UNICODE _CRT_SECURE_NO_WARNINGS _WINSOCK_DEPRECATED_NO_WARNINGS CC_TARGET_OS_WIN32>
    HAVE_STRUCT_TIMESPEC=1
    _SILENCE_STDEXT_HASH_DEPRECATION_WARNINGS=1
    GCLIENT_USE_COCOS2DX=1
    GCLIENT_ENABLE_COCOS2DX=1
    AX_ENABLE_EXT_SPINE=1
    $<$<BOOL:${GCLIENT_ENABLE_LUAPROFILER}>:GCLIENT_ENABLE_LUAPROFILER=1>
    $<$<BOOL:${_KESTREL_STRICT_QA_ACTIVE}>:KESTREL_STRICT_QA=1;KESTREL_STRICT_TEST_MODE=1>
)

if(NOT KESTREL_DEFAULT_MAPI_URL STREQUAL "")
    target_compile_definitions(gclient_build_options INTERFACE
        KESTREL_DEFAULT_MAPI_URL="${KESTREL_DEFAULT_MAPI_URL}"
    )
endif()
if(NOT KESTREL_DEFAULT_GAME_HOST STREQUAL "")
    target_compile_definitions(gclient_build_options INTERFACE
        KESTREL_DEFAULT_GAME_HOST="${KESTREL_DEFAULT_GAME_HOST}"
    )
endif()
if(KESTREL_DEFAULT_GAME_PORT GREATER 0)
    target_compile_definitions(gclient_build_options INTERFACE
        KESTREL_DEFAULT_GAME_PORT=${KESTREL_DEFAULT_GAME_PORT}
    )
endif()

if(MSVC)
    target_compile_options(gclient_build_options INTERFACE
        /W3 ${_GCLIENT_MP} ${_GCLIENT_FS} /utf-8 /EHsc /permissive- /Zc:__cplusplus /Zc:char8_t- /bigobj
        "$<$<OR:$<CONFIG:Release>,$<CONFIG:RelWithDebInfo>>:${_GCLIENT_DEBUG_FLAG};/O2;/Oi>"
    )
    if(_KESTREL_SANITIZERS_ACTIVE)
        target_compile_options(gclient_build_options INTERFACE /fsanitize=address)
        target_compile_definitions(gclient_build_options INTERFACE
            _DISABLE_VECTOR_ANNOTATION=1
            _DISABLE_STRING_ANNOTATION=1
        )
    endif()
else()
    target_compile_options(gclient_build_options INTERFACE -fno-char8_t)
    if(_KESTREL_SANITIZERS_ACTIVE)
        target_compile_options(gclient_build_options INTERFACE
            -fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all
        )
        target_link_options(gclient_build_options INTERFACE -fsanitize=address,undefined)
    endif()
endif()

function(gclient_stage_asan_runtime_dll TARGET_NAME)
    if(WIN32 AND MSVC AND _KESTREL_SANITIZERS_ACTIVE)
        get_filename_component(_msvc_bin_dir "${CMAKE_CXX_COMPILER}" DIRECTORY)
        find_file(_gclient_asan_dll
            NAMES clang_rt.asan_dynamic-x86_64.dll
            HINTS "${_msvc_bin_dir}" "${_msvc_bin_dir}/../x64" "${_msvc_bin_dir}/../../Hostx64/x64"
            NO_CACHE
        )
        if(_gclient_asan_dll AND EXISTS "${_gclient_asan_dll}")
            add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${_gclient_asan_dll}"
                    "$<TARGET_FILE_DIR:${TARGET_NAME}>"
                COMMENT "Staging clang_rt.asan_dynamic-x86_64.dll for ${TARGET_NAME}"
                VERBATIM
            )
        endif()
    endif()
endfunction()

function(gclient_apply_exe_link_options TARGET_NAME)
    if(MSVC)
        target_link_options(${TARGET_NAME} PRIVATE
            /LARGEADDRESSAWARE
            $<$<OR:$<CONFIG:Release>,$<CONFIG:RelWithDebInfo>>:/DEBUG:FULL /OPT:REF /OPT:ICF /INCREMENTAL:NO>
        )
    elseif(_KESTREL_SANITIZERS_ACTIVE)
        target_link_options(${TARGET_NAME} PRIVATE -fsanitize=address,undefined)
    endif()
endfunction()

# ==============================================================================
# 5.5 Pure Codec Core & Shared Precompiled Header Anchor (`kestrel_pch_anchor`)
# ==============================================================================
kestrel_define_codec_core_target()

if(GCLIENT_EXPERIMENT_PCH)
    add_library(kestrel_pch_anchor STATIC src/common/KestrelPchAnchor.cpp)
    target_include_directories(kestrel_pch_anchor PUBLIC ${GCLIENT_INCLUDE_DIRS})
    target_link_libraries(kestrel_pch_anchor PUBLIC gclient_build_options gclient_axmol_interface)
    target_precompile_headers(kestrel_pch_anchor PUBLIC
        "$<$<COMPILE_LANGUAGE:CXX>:<algorithm$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<atomic$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<chrono$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<cmath$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<cstdint$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<cstdio$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<cstring$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<functional$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<memory$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<mutex$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<optional$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<span$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<string$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<string_view$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<unordered_map$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<unordered_set$<ANGLE-R>>"
        "$<$<COMPILE_LANGUAGE:CXX>:<vector$<ANGLE-R>>"
    )
endif()

# ==============================================================================
# 6. Modular src/ Subsystems
# ==============================================================================
add_library(gclient_diagnostics STATIC
    src/diagnostics/CrashAndTelemetry.h
    src/diagnostics/CrashAndTelemetry.cpp
    src/diagnostics/UiDevToolsServer.h
    src/diagnostics/UiDevToolsServer.cpp
    ${GCLIENT_COMMON_HEADERS}
)
target_include_directories(gclient_diagnostics PUBLIC ${GCLIENT_INCLUDE_DIRS})
target_link_libraries(gclient_diagnostics
    PUBLIC
        gclient_build_options
        gclient_axmol_interface
    PRIVATE
        $<$<PLATFORM_ID:Windows>:dbghelp psapi ws2_32>
)
if(GCLIENT_EXPERIMENT_PCH)
    target_precompile_headers(gclient_diagnostics REUSE_FROM kestrel_pch_anchor)
endif()
if(GCLIENT_EXPERIMENT_UNITY)
    set_target_properties(gclient_diagnostics PROPERTIES UNITY_BUILD ON UNITY_BUILD_BATCH_SIZE 8)
endif()

add_library(gclient_compat STATIC
    src/compat/Axmol226Compat.h
    src/compat/Axmol226Compat.cpp
    src/compat/Lua226CompatShim.h
    src/compat/Lua226CompatShim.cpp
    ${GCLIENT_COMMON_HEADERS}
)
target_include_directories(gclient_compat PUBLIC ${GCLIENT_INCLUDE_DIRS})
target_link_libraries(gclient_compat PUBLIC
    gclient_build_options
    gclient_axmol_interface
    gclient_diagnostics
)
if(GCLIENT_EXPERIMENT_PCH)
    target_precompile_headers(gclient_compat REUSE_FROM kestrel_pch_anchor)
endif()
if(GCLIENT_EXPERIMENT_UNITY)
    set_target_properties(gclient_compat PROPERTIES UNITY_BUILD ON UNITY_BUILD_BATCH_SIZE 8)
endif()

function(gclient_add_module MODULE_NAME SUBDIR)
    set(mod_dir "${CMAKE_CURRENT_SOURCE_DIR}/src/${SUBDIR}")
    file(GLOB_RECURSE mod_sources CONFIGURE_DEPENDS
        "${mod_dir}/*.cpp"
        "${mod_dir}/*.cc"
        "${mod_dir}/*.c"
        "${mod_dir}/*.h"
        "${mod_dir}/*.hpp"
    )

    add_library(${MODULE_NAME} STATIC ${mod_sources} ${GCLIENT_COMMON_HEADERS})
    if(GCLIENT_EXPERIMENT_PCH)
        target_precompile_headers(${MODULE_NAME} REUSE_FROM kestrel_pch_anchor)
    endif()
    # Generated/manual Lua bindings deliberately define translation-unit-local
    # ToluaObjTag specializations. Combining them violates the ODR in a unity TU.
    # Keep that entire module separate; other modules remain eligible for unity.
    if(GCLIENT_EXPERIMENT_UNITY AND NOT MODULE_NAME STREQUAL "gclient_bindings")
        set_target_properties(${MODULE_NAME} PROPERTIES UNITY_BUILD ON UNITY_BUILD_BATCH_SIZE 8)
    endif()
    target_include_directories(${MODULE_NAME} PUBLIC ${GCLIENT_INCLUDE_DIRS} "${mod_dir}")
    target_link_libraries(${MODULE_NAME} PUBLIC
        gclient_build_options
        gclient_axmol_interface
        gclient_compat
        gclient_diagnostics
        gclient_proto
        SQLite::SQLite3
        CURL::libcurl
        OpenSSL::SSL
        OpenSSL::Crypto
        ZLIB::ZLIB
        $<$<BOOL:${GCLIENT_ZSTD_TARGET}>:${GCLIENT_ZSTD_TARGET}>
        $<$<PLATFORM_ID:Windows>:ws2_32 bcrypt crypt32 user32 gdi32 advapi32>
    )
    if(GCLIENT_ZSTD_TARGET)
        target_compile_definitions(${MODULE_NAME} PUBLIC GCLIENT_ENABLE_ZSTD=1)
    endif()
    if(TARGET simdjson)
        target_link_libraries(${MODULE_NAME} PUBLIC simdjson)
        target_compile_definitions(${MODULE_NAME} PUBLIC GCLIENT_USE_SIMDJSON=1)
    endif()
endfunction()

gclient_add_module(gclient_assets   assets)
gclient_add_module(gclient_net      net)
gclient_add_module(gclient_platform platform)
gclient_add_module(gclient_update   update)
gclient_add_module(gclient_ui       ui)
gclient_add_module(gclient_bindings bindings)

# Cross-module static library references (bindings <-> net / assets / platform / ui)
target_link_libraries(gclient_bindings PUBLIC
    gclient_assets
    gclient_net
    gclient_platform
    gclient_update
    gclient_ui
)
target_link_libraries(gclient_platform PUBLIC gclient_assets)

# Aggregate Axmol runtime target grouping all engine-coupled subsystems
add_library(kestrel_axmol_runtime INTERFACE)
target_link_libraries(kestrel_axmol_runtime INTERFACE
    gclient_build_options
    gclient_bindings
    gclient_assets
    gclient_net
    gclient_platform
    gclient_update
    gclient_ui
    gclient_compat
    gclient_diagnostics
    gclient_proto
    gclient_axmol_interface
)

# ==============================================================================
# 7. Main Windows x64 Executable Target (GCLIENT.exe + GCLIENT.pdb + axslc)
# ==============================================================================
set(GCLIENT_APP_SOURCES
    src/main.cpp
    src/AppDelegate.h
    src/AppDelegateInternal.h
    src/AppDelegate.cpp
    src/AppDelegate_Lua.cpp
    src/AppDelegate_Headless.cpp
    ${GCLIENT_COMMON_HEADERS}
)
if(WIN32)
    add_executable(${APP_NAME} WIN32 ${GCLIENT_APP_SOURCES})
else()
    add_executable(${APP_NAME} ${GCLIENT_APP_SOURCES})
endif()

target_include_directories(${APP_NAME} PRIVATE ${GCLIENT_INCLUDE_DIRS})
if(GCLIENT_EXPERIMENT_PCH)
    target_precompile_headers(${APP_NAME} REUSE_FROM kestrel_pch_anchor)
endif()

# Plain target_link_libraries signature MUST be retained for ax_setup_app_config() compatibility (CMP0023)
target_link_libraries(${APP_NAME}
    kestrel_axmol_runtime
    ${_AX_EXTENSION_LIBS}
    ${_AX_CORE_LIB}
    SQLite::SQLite3
    protobuf::libprotobuf
    $<$<PLATFORM_ID:Windows>:ws2_32 bcrypt crypt32 user32 gdi32 advapi32 dbghelp psapi shell32 comdlg32 shlwapi ole32 winmm opengl32>
    $<$<NOT:$<PLATFORM_ID:Windows>>:pthread dl>
)

# Configure Axmol app layout (bin/gclient/<Config>, /STACK:4194304, /SUBSYSTEM:WINDOWS, axslc shaders)
ax_setup_app_config(${APP_NAME})

set_target_properties(${APP_NAME} PROPERTIES OUTPUT_NAME "GCLIENT")
gclient_apply_exe_link_options(${APP_NAME})
gclient_stage_asan_runtime_dll(${APP_NAME})

if(WINDOWS AND NOT _AX_USE_PREBUILT)
    ax_sync_target_dlls(${APP_NAME} LUA)
endif()

# ==============================================================================
# 8. Automated Regression, LuaJIT 2.1 x64 ABI & Shim Test Suite (CTest)
# ==============================================================================
if(GCLIENT_BUILD_TESTS)
    set(BUILD_TESTING ON CACHE BOOL "Enable CTest targets for Kestrel Canvas" FORCE)
    enable_testing()
    find_package(Python3 COMPONENTS Interpreter QUIET)

    function(gclient_stage_test_runtime_dlls TEST_TARGET)
        if(WIN32)
            add_custom_command(TARGET ${TEST_TARGET} POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    $<TARGET_RUNTIME_DLLS:${TEST_TARGET}>
                    $<TARGET_FILE_DIR:${TEST_TARGET}>
                COMMAND_EXPAND_LISTS
                VERBATIM
            )
        endif()
    endfunction()

    function(gclient_add_cpp_test TARGET_NAME)
        cmake_parse_arguments(TEST "" "MAIN_SOURCE" "SOURCES;DEFINITIONS;LIBS;WIN32_LIBS;TEST_ARGS" ${ARGN})
        if(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/${TEST_MAIN_SOURCE}")
            return()
        endif()

        add_executable(${TARGET_NAME}
            "${TEST_MAIN_SOURCE}"
            "${CMAKE_CURRENT_SOURCE_DIR}/tests/TestHarness.h"
            ${GCLIENT_COMMON_HEADERS}
            ${TEST_SOURCES}
        )
        target_compile_features(${TARGET_NAME} PRIVATE cxx_std_20)
        target_include_directories(${TARGET_NAME} PRIVATE
            ${GCLIENT_INCLUDE_DIRS}
            "${CMAKE_CURRENT_SOURCE_DIR}/tests"
        )
        target_compile_definitions(${TARGET_NAME} PRIVATE
            ${TEST_DEFINITIONS}
            $<$<BOOL:${_KESTREL_STRICT_QA_ACTIVE}>:KESTREL_STRICT_QA=1;KESTREL_STRICT_TEST_MODE=1>
            $<$<PLATFORM_ID:Windows>:WIN32_LEAN_AND_MEAN NOMINMAX UNICODE _UNICODE _CRT_SECURE_NO_WARNINGS>
        )
        target_link_libraries(${TARGET_NAME} PRIVATE
            ${TEST_LIBS}
            $<$<PLATFORM_ID:Windows>:${TEST_WIN32_LIBS}>
            $<$<NOT:$<PLATFORM_ID:Windows>>:pthread dl>
        )
        if(MSVC)
            target_compile_options(${TARGET_NAME} PRIVATE /W3 /utf-8 /EHsc /permissive- /Zc:char8_t- ${_GCLIENT_FS} ${_GCLIENT_DEBUG_FLAG})
            if(_KESTREL_SANITIZERS_ACTIVE)
                target_compile_options(${TARGET_NAME} PRIVATE /fsanitize=address)
                target_compile_definitions(${TARGET_NAME} PRIVATE
                    _DISABLE_VECTOR_ANNOTATION=1
                    _DISABLE_STRING_ANNOTATION=1
                )
            endif()
            gclient_apply_exe_link_options(${TARGET_NAME})
        else()
            target_compile_options(${TARGET_NAME} PRIVATE -fno-char8_t)
            if(_KESTREL_SANITIZERS_ACTIVE)
                target_compile_options(${TARGET_NAME} PRIVATE
                    -fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all
                )
            endif()
            gclient_apply_exe_link_options(${TARGET_NAME})
        endif()
        gclient_stage_test_runtime_dlls(${TARGET_NAME})
        gclient_stage_asan_runtime_dll(${TARGET_NAME})
        add_test(NAME ${TARGET_NAME} COMMAND ${TARGET_NAME} ${TEST_TEST_ARGS})
    endfunction()

    gclient_add_cpp_test(gclient_win32_regression_tests
        MAIN_SOURCE tests/test_win32_regression.cpp
        SOURCES
            src/assets/BtDecryptHook.cpp
            src/assets/PlistbLoader.cpp
            src/assets/SpineJsonCompat.cpp
            src/assets/XmlbArmatureLoader.cpp
            src/compat/Lua226CompatShim.cpp
            src/net/Amf3Module.cpp
            src/net/LCPacket.cpp
            src/net/CConnection.cpp
            src/net/CNetwork.cpp
            src/platform/AccountAuthProvider.cpp
            src/platform/BtPlatformWin32.cpp
            src/platform/tolua_Platform.cpp
            src/ui/ZYWebViewWin32.cpp
            src/update/AtomicHotUpdater.cpp
            src/diagnostics/CrashAndTelemetry.cpp
            src/diagnostics/UiDevToolsServer.cpp
            src/bindings/NetworkResilienceHook.cpp
        DEFINITIONS
            GCLIENT_STANDALONE_BUILD=1
            GCLIENT_STANDALONE_LUA_CALLBACKS=1
            $<$<PLATFORM_ID:Windows>:_WINSOCK_DEPRECATED_NO_WARNINGS>
        LIBS
            luajit ZLIB::ZLIB SQLite::SQLite3 CURL::libcurl OpenSSL::SSL OpenSSL::Crypto
        WIN32_LIBS
            ws2_32 bcrypt crypt32 dbghelp psapi user32 gdi32 advapi32 shell32
    )

    gclient_add_cpp_test(gclient_luajit_abi_tests
        MAIN_SOURCE tests/test_luajit_abi.cpp
        SOURCES
            src/net/Amf3Module.cpp
            src/compat/Lua226CompatShim.cpp
            src/diagnostics/CrashAndTelemetry.cpp
        LIBS
            luajit
        WIN32_LIBS
            dbghelp psapi kernel32
    )

    gclient_add_cpp_test(gclient_cobalt_relay_e2e_tests
        MAIN_SOURCE tests/test_cobalt_relay_e2e.cpp
        SOURCES
            src/assets/BtDecryptHook.cpp
            src/net/Amf3Module.cpp
            src/net/LCPacket.cpp
            src/net/CConnection.cpp
            src/net/CNetwork.cpp
            src/update/AtomicHotUpdater.cpp
        DEFINITIONS
            GCLIENT_STANDALONE_BUILD=1
            GCLIENT_WITH_LUAJIT_AMF3=1
            $<$<PLATFORM_ID:Windows>:_WINSOCK_DEPRECATED_NO_WARNINGS>
        LIBS
            luajit ZLIB::ZLIB OpenSSL::Crypto
        WIN32_LIBS
            ws2_32 bcrypt crypt32 user32 advapi32 shell32
        TEST_ARGS
            --self-test
    )

    if(Python3_Interpreter_FOUND AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_patch_and_pe_validator.py")
        add_test(
            NAME gclient_python_patch_and_pe_tests
            COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_patch_and_pe_validator.py"
            WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        )
    endif()
endif()

if(KESTREL_BUILD_FUZZERS AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/fuzz/CMakeLists.txt")
    add_subdirectory(fuzz)
endif()
