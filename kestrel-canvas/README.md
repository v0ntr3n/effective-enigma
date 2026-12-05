# Kestrel Canvas (Axmol v2.11.5 Win64)

## Run
Keep `axslc/` and staged `.dll` files beside `GCLIENT.exe`:
```powershell
.\GCLIENT.exe --resources-dir "D:\OMG3Q_Resources\Resources_Axmol_Converted"
.\GCLIENT.exe --validate-assets --resources-dir "D:\OMG3Q_Resources\Resources_Axmol_Converted"
```

## Build (Windows x64, VS 2022 + CMake >= 3.25 + vcpkg)
```powershell
vcpkg install protobuf:x64-windows sqlite3:x64-windows
git clone --branch v2.11.5 --depth 1 https://github.com/axmolengine/axmol.git external/axmol
$env:AX_ROOT = (Resolve-Path external/axmol).Path
pwsh -NoProfile -ExecutionPolicy Bypass -Command "& { $Global:is_axmol_engine = $true; Set-Location $env:AX_ROOT; . ./1k/1kiss.ps1 -setupOnly -prefix ./tools/external }"
cmake -B build -G "Visual Studio 17 2022" -A x64 `
  -DGCLIENT_AXMOL_ROOT="$env:AX_ROOT" `
  -DGCLIENT_VCPKG_INSTALLED_DIR="$env:VCPKG_INSTALLATION_ROOT/installed/x64-windows" `
  -DGCLIENT_BUILD_TESTS=ON
cmake --build build --config Release --parallel
ctest --test-dir build -C Release --output-on-failure --verbose
```