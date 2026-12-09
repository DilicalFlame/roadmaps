#!/usr/bin/env pwsh
# make.ps1: the Makefile's targets for PowerShell, when GNU make is not installed.
# Runs the tests of every project: CMakeLists.txt, package.json or pyproject.toml.
#   ./make.ps1 [test|test-cpp|test-web|test-py|clean]   (default: test)
$ErrorActionPreference = 'Stop'

function Get-Projects([string] $Marker) {  # projects/<name> folders that hold Marker
    @(Get-ChildItem projects -Directory -ErrorAction Ignore | Sort-Object Name |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName $Marker) } |
        ForEach-Object { "projects/$($_.Name)" })
}

function Invoke-In([string] $Dir, [scriptblock] $Block) {  # run Block inside Dir, stop on failure
    "== $Dir"
    Push-Location -LiteralPath $Dir
    try { & $Block; if ($LASTEXITCODE) { exit $LASTEXITCODE } } finally { Pop-Location }
}

function Test-Cpp([string] $BuildType) {
    foreach ($p in Get-Projects CMakeLists.txt) {
        Invoke-In $p {
            & cmake -S . -B build "-DCMAKE_BUILD_TYPE=$BuildType" > $null
            if (-not $LASTEXITCODE) { & cmake --build build -j }
            if (-not $LASTEXITCODE) { & ctest --test-dir build --output-on-failure }
        }
    }
}

function Test-Py { foreach ($p in Get-Projects pyproject.toml) { Invoke-In $p { & python -m pytest -q } } }
function Test-Web { foreach ($p in Get-Projects package.json) { Invoke-In $p { & npm ci --silent; if (-not $LASTEXITCODE) { & npm test } } } }

Push-Location -LiteralPath $PSScriptRoot
try {
    $targets = if ($args.Count) { $args } else { @('test') }
    foreach ($t in $targets) {
        switch -Exact ($t) {
            'test' { Test-Cpp RelWithDebInfo; Test-Web; Test-Py }
            'test-cpp' { Test-Cpp RelWithDebInfo }
            'test-web' { Test-Web }
            'test-py' { Test-Py }
            'clean' { foreach ($p in Get-Projects CMakeLists.txt) { Remove-Item -LiteralPath "$p/build" -Recurse -Force -ErrorAction Ignore } }
            default { [Console]::Error.WriteLine("make.ps1: no target $t"); exit 2 }
        }
    }
} finally {
    Pop-Location
}
