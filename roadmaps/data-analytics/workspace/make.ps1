#!/usr/bin/env pwsh
# make.ps1: the Makefile's targets for PowerShell, when GNU make is not installed.
# Runs the tests of every project (pyproject.toml, DESCRIPTION, dbt_project.yml) and every analysis.
#   ./make.ps1 [test|test-py|test-r|test-dbt|analyses|clean]   (default: test)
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

function Test-Py { foreach ($p in Get-Projects pyproject.toml) { Invoke-In $p { & python -m pytest -q } } }
function Test-R { foreach ($p in Get-Projects DESCRIPTION) { "== $p"; & Rscript -e "devtools::test('$p')"; if ($LASTEXITCODE) { exit $LASTEXITCODE } } }
function Test-Dbt { foreach ($p in Get-Projects dbt_project.yml) { Invoke-In $p { & dbt build } } }
function Invoke-Analyses {  # each analysis has a run.ps1 or a run.sh
    foreach ($a in Get-ChildItem analyses -Directory -ErrorAction Ignore | Sort-Object Name) {
        if (Test-Path -LiteralPath "$($a.FullName)/run.ps1") { Invoke-In "analyses/$($a.Name)" { & pwsh -NoProfile -File ./run.ps1 } }
        elseif (Test-Path -LiteralPath "$($a.FullName)/run.sh") { Invoke-In "analyses/$($a.Name)" { & sh run.sh } }
    }
}

Push-Location -LiteralPath $PSScriptRoot
try {
    $targets = if ($args.Count) { $args } else { @('test') }
    foreach ($t in $targets) {
        switch -Exact ($t) {
            'test' { Test-Py; Test-R; Test-Dbt }
            'test-py' { Test-Py }
            'test-r' { Test-R }
            'test-dbt' { Test-Dbt }
            'analyses' { Invoke-Analyses }
            'clean' { Get-ChildItem data/processed -Force -ErrorAction Ignore | Where-Object Name -notlike '.*' | Remove-Item -Recurse -Force }
            default { [Console]::Error.WriteLine("make.ps1: no target $t"); exit 2 }
        }
    }
} finally {
    Pop-Location
}
