#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id>     start a quest folder from templates/quest
#   ./q.ps1 check <rank> <id>   build with Make and CMake, then prove a second build does nothing
#   ./q.ps1 ls                  list quest folders
#   ./q.ps1 clean               remove every quest's build/ folder
# Set ROADMAPS to your clone of the roadmaps repository to copy the brief into NOTES.md.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$root = $PSScriptRoot

function Die([string] $Message) { [Console]::Error.WriteLine("q: $Message"); exit 1 }

function Show-Help {
    foreach ($line in Get-Content -LiteralPath $PSCommandPath | Select-Object -Skip 2) {
        if (-not $line.StartsWith('#')) { break }
        $line -replace '^# ?', ''
    }
}

function Get-QuestDir([object[]] $Quest) {
    if ($Quest.Count -ne 2) { Die 'need <rank> <id>' }
    $rank = ([string] $Quest[0]).ToUpper()
    if ($rank -cnotin 'E', 'D', 'C', 'B', 'A', 'S', 'N') { Die 'rank must be one of E D C B A S N' }
    "$root/quests/$rank/$($Quest[1])"
}

function Get-Brief([string] $Id) {  # the quest brief from system.py show, or nothing
    $system = if ($env:ROADMAPS) { Join-Path $env:ROADMAPS 'system.py' }
    if (-not $system -or -not (Test-Path -LiteralPath $system)) { return }
    $python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
    if (-not $python) { return }
    $saved = $env:PYTHONUTF8, [Console]::OutputEncoding
    try {
        $env:PYTHONUTF8 = '1'
        [Console]::OutputEncoding = [Text.Encoding]::UTF8
        $brief = @(& $python $system show build-systems $Id)
        if ($LASTEXITCODE) { [Console]::Error.WriteLine("q: could not fetch the brief for $Id") }
        $brief
    } finally {
        $env:PYTHONUTF8, [Console]::OutputEncoding = $saved
    }
}

function Invoke-Native {  # run a command and stop on failure, like set -e
    $exe, $rest = $args
    & $exe @rest
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)

switch -Exact ($cmd) {
    'new' {
        $dir = Get-QuestDir $rest
        $id = [string] $rest[1]
        if (Test-Path -LiteralPath $dir) { Die "already exists: $dir" }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Get-ChildItem -LiteralPath "$root/templates/quest" -Force | Copy-Item -Destination $dir -Recurse -Force
        foreach ($f in 'Makefile', 'CMakeLists.txt', 'NOTES.md', 'src/main.c') {
            $text = [IO.File]::ReadAllText("$dir/$f").Replace('@ID@', $id)
            [IO.File]::WriteAllText("$dir/$f", $text)
        }
        if ($env:ROADMAPS -and (Test-Path -LiteralPath (Join-Path $env:ROADMAPS 'system.py'))) {
            $brief = @(Get-Brief $id)
            Add-Content -LiteralPath "$dir/NOTES.md" -Value ((@('', '```text') + $brief + '```') -join "`n") -NoNewline
            Add-Content -LiteralPath "$dir/NOTES.md" -Value "`n" -NoNewline
        }
        "created $dir"
    }
    'check' {
        $dir = Get-QuestDir $rest
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) { Die "no such quest: $dir" }
        if (Test-Path -LiteralPath "$dir/Makefile") {
            '== make'
            Invoke-Native make -C $dir
            & make -C $dir -q all
            if ($LASTEXITCODE) { Die 'make: a second build would still do work' }
        }
        if (Test-Path -LiteralPath "$dir/CMakeLists.txt") {
            '== cmake'
            Invoke-Native cmake -S $dir -B "$dir/build/cmake" -G Ninja
            Invoke-Native cmake --build "$dir/build/cmake"
            $out = (& cmake --build "$dir/build/cmake" -- -n -d explain 2>&1) -join "`n"
            if (-not $out.Contains('no work to do')) { $out; Die 'cmake: a second build would still do work' }
        }
        'clean incremental build: nothing left to do'
    }
    'ls' {
        if (Test-Path -LiteralPath "$root/quests") {
            Get-ChildItem -LiteralPath "$root/quests" -Directory | Get-ChildItem -Directory |
                ForEach-Object { 'quests/{0}/{1}' -f $_.Parent.Name, $_.Name } | Sort-Object -CaseSensitive
        }
    }
    'clean' {
        foreach ($top in "$root/quests", "$root/projects") {
            if (-not (Test-Path -LiteralPath $top)) { continue }
            # Deepest first, so a build/ inside another build/ is gone before its parent.
            Get-ChildItem -LiteralPath $top -Recurse -Directory -Force -Filter build |
                Sort-Object { $_.FullName.Length } -Descending |
                ForEach-Object { if (Test-Path -LiteralPath $_.FullName) { Remove-Item -LiteralPath $_.FullName -Recurse -Force } }
        }
    }
    default { Show-Help }
}
