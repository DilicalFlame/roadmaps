#!/usr/bin/env pwsh
# make.ps1: the Makefile's targets for PowerShell, when GNU make is not installed.
#   ./make.ps1                                    build everything that changed
#   ./make.ps1 Q=quests/tikz/first-tikz-picture   build one quest
#   ./make.ps1 check                              list warnings in every log
#   ./make.ps1 clean                              let latexmk remove generated files
$ErrorActionPreference = 'Stop'
$lab = $PSScriptRoot
$target = 'all'; $quest = ''
foreach ($a in $args) {
    if ("$a" -like 'Q=*') { $quest = "$a".Substring(2) } else { $target = "$a" }
}
$sep = [IO.Path]::PathSeparator
$env:TEXINPUTS = "$lab/texmf//$sep"
Push-Location -LiteralPath $lab
try {
    $mains = if ($quest) { @("$quest/main.tex") } else {
        @(Get-ChildItem quests -Directory -ErrorAction Ignore | Get-ChildItem -Directory |
            Where-Object { Test-Path -LiteralPath "$($_.FullName)/main.tex" } |
            ForEach-Object { "quests/$($_.Parent.Name)/$($_.Name)/main.tex" } | Sort-Object)
    }
    switch -Exact ($target) {
        'all' {
            foreach ($f in $mains) {
                $d = Split-Path $f
                "== $($d -replace '\\', '/')"
                Push-Location -LiteralPath $d
                try { & latexmk -r "$lab/latexmkrc" -silent main.tex } finally { Pop-Location }
                if ($LASTEXITCODE) { exit $LASTEXITCODE }
            }
        }
        'check' {
            & pwsh -NoProfile -File scripts/check-logs.ps1 quests
            exit $LASTEXITCODE
        }
        'clean' {
            foreach ($f in $mains) {
                Push-Location -LiteralPath (Split-Path $f)
                try { & latexmk -r "$lab/latexmkrc" -C -silent main.tex } finally { Pop-Location }
            }
        }
        default { [Console]::Error.WriteLine("make.ps1: no target $target (use all, check or clean)"); exit 2 }
    }
} finally {
    Pop-Location
}
