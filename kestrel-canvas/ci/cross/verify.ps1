param([Parameter(Mandatory=$true)][string]$ArtifactDir)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path $ArtifactDir).Path
$project = (Resolve-Path kestrel-canvas).Path
$vswhere = Join-Path "${env:ProgramFiles(x86)}" 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = (& $vswhere -version '[17.0,18.0)' -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath).Trim()
if (-not $vs) { throw 'VS2022 required for PE audit' }
$redist = Get-ChildItem "$vs\VC\Redist\MSVC" -Directory | Sort-Object Name -Descending |
    ForEach-Object { Join-Path $_.FullName 'x64\Microsoft.VC143.CRT' } |
    Where-Object { Test-Path $_ } | Select-Object -First 1
$dumpbin = Get-ChildItem "$vs\VC\Tools\MSVC" -Recurse -Filter dumpbin.exe |
    Where-Object { $_.FullName -match 'Hostx64\\x64' } | Select-Object -First 1 -ExpandProperty FullName
if (-not $redist -or -not $dumpbin) { throw 'Missing VC redist or dumpbin' }
$stage = Join-Path $root 'verified'
New-Item -ItemType Directory -Force $stage | Out-Null
$auditArgs = @(
    "$project/tools/audit_pe_dependencies.py", $stage, '--arch', 'x64',
    '--stage-from-root-exe', "$root/bin/GCLIENT.exe",
    '--dynamic-root-dll', 'libEGL.dll', '--dynamic-root-dll', 'libGLESv2.dll',
    '--dynamic-root-dll', 'd3dcompiler_47.dll',
    '--search-dir', "$root/bin", '--search-dir', "$root/runtime", '--search-dir', $redist,
    '--require-app-local-vc-redist', '--fail-on-unreferenced', '--dumpbin', $dumpbin
)
& python @auditArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Copy-Item -Recurse "$root/axslc" "$stage/axslc"
$env:PATH = "$stage;$root/bin;$root/runtime;$redist;$env:PATH"
$plan = Get-Content "$root/ctest-plan.json" -Raw | ConvertFrom-Json
if ($plan.tests.Count -lt 4) { throw 'Incomplete CTest plan' }
foreach ($test in $plan.tests) {
    $cmd = @($test.command)
    if ($cmd.Count -eq 0) { throw "Missing command: $($test.name)" }
    $name = Split-Path $cmd[0] -Leaf
    $args2 = @($cmd | Select-Object -Skip 1)
    Write-Host "Running $($test.name)"
    Push-Location $project
    try {
        if ($name -match '^python[0-9.]*$') {
            $args2 = @($args2 | ForEach-Object { $_.Replace('/work/kestrel-canvas', $project) })
            & python @args2
        } elseif ($name -match '\.exe$' -and (Test-Path "$root/bin/$name")) {
            & "$root/bin/$name" @args2
        } else {
            throw "Unmapped CTest command: $($cmd[0])"
        }
        if ($LASTEXITCODE -ne 0) { throw "Failed: $($test.name)" }
    } finally { Pop-Location }
}
& pwsh -NoProfile -ExecutionPolicy Bypass -File "$project/tools/smoke_test_win32.ps1" -ArtifactDir $stage -ReportPath "$stage/smoke-test-report.json"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
