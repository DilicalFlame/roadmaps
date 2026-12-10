#!/usr/bin/env pwsh
#Requires -Version 7.0

<#
.SYNOPSIS
    q: helper for the shell workspace in PowerShell 7 (the same commands as ./q).
.DESCRIPTION
    ./q.ps1 new <rank> <id> [sh|ps1|cmd]...   start a quest folder (default: ps1)
    ./q.ps1 check <rank> <id>                 lint and test a quest with every tool installed
    ./q.ps1 shells <rank> <id> [script]       run a quest's script under every POSIX shell found
    ./q.ps1 ls                                list quest folders
    Set ROADMAPS to your clone of the roadmaps repository to copy the brief into NOTES.md.
.EXAMPLE
    ./q.ps1 new e first-batch cmd ps1
.EXAMPLE
    ./q.ps1 check e first-batch
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)] [ValidateSet('new', 'check', 'shells', 'ls', 'help')] [string] $Command = 'help',
    [Parameter(Position = 1)] [ValidateSet('E', 'D', 'C', 'B', 'A', 'S', 'N')] [string] $Rank,
    [Parameter(Position = 2)] [ValidatePattern('^[a-z0-9-]+$')] [string] $Id,
    [Parameter(Position = 3, ValueFromRemainingArguments)] [string[]] $Kind = @('ps1')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$dir = if ($Rank -and $Id) { Join-Path $root 'quests' $Rank.ToUpper() $Id }

function Copy-Template([string] $Name, [string] $Eol = "`n") {
    $text = (Get-Content -Raw (Join-Path $root 'templates' 'quest' $Name)) -replace '@ID@', $Id
    $text = ($text -replace "`r`n", "`n") -replace "`n", $Eol
    [IO.File]::WriteAllText((Join-Path $dir $Name), $text)
}

function Test-Tool([string] $Name) { [bool] (Get-Command $Name -CommandType Application -ErrorAction Ignore) }

function Get-QuestFiles([string] $Filter) { @(Get-ChildItem -LiteralPath $dir -File -Filter $Filter | ForEach-Object FullName) }

switch ($Command) {
    'new' {
        if (-not $dir) { throw 'need <rank> <id>' }
        foreach ($k in $Kind) { if ($k -cnotin 'sh', 'ps1', 'cmd') { throw "unknown kind: $k (use sh, ps1 or cmd)" } }
        if (Test-Path $dir) { throw "already exists: $dir" }
        New-Item -ItemType Directory -Path $dir | Out-Null
        foreach ($k in $Kind) {
            switch ($k) {
                'sh'  { Copy-Template 'main.sh'; Copy-Template 'main.bats'; if (-not $IsWindows) { & chmod +x (Join-Path $dir 'main.sh') } }
                'ps1' { Copy-Template 'main.ps1'; Copy-Template 'main.Tests.ps1' }
                'cmd' { Copy-Template 'main.cmd' "`r`n" }
            }
        }
        Copy-Template 'NOTES.md'
        if ($env:ROADMAPS -and (Test-Path (Join-Path $env:ROADMAPS 'system.py'))) {
            $python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
            $encoding = [Console]::OutputEncoding
            [Console]::OutputEncoding = [Text.Encoding]::UTF8
            $brief = if ($python) { & $python (Join-Path $env:ROADMAPS 'system.py') show shell $Id }
            [Console]::OutputEncoding = $encoding
            if ($python -and -not $LASTEXITCODE) {
                Add-Content (Join-Path $dir 'NOTES.md') -Value @('', '```text', $brief, '```')
            } else {
                Write-Warning "q: could not fetch the brief for $Id"
            }
        }
        "created $dir"
    }
    'check' {
        if (-not $dir -or -not (Test-Path $dir)) { throw "no such quest: $dir" }
        $failed = $false
        $sh = Get-QuestFiles '*.sh'
        if ($sh) {
            foreach ($tool in @(@('shellcheck', '-x'), @('shfmt', '-d'))) {
                if (Test-Tool $tool[0]) {
                    "== $($tool -join ' ')"
                    & $tool[0] $tool[1] @sh
                    if ($LASTEXITCODE) { $failed = $true }
                } else {
                    "skip: $($tool[0]) not installed"
                }
            }
        }
        $bats = Get-QuestFiles '*.bats'
        if ($bats) {
            if (Test-Tool bats) { '== bats'; & bats @bats; if ($LASTEXITCODE) { $failed = $true } } else { 'skip: bats not installed' }
        }
        if (Get-QuestFiles '*.ps1') {
            if (Get-Module -ListAvailable PSScriptAnalyzer) {
                '== Invoke-ScriptAnalyzer'
                $issues = Invoke-ScriptAnalyzer -Path $dir -Settings (Join-Path $root 'PSScriptAnalyzerSettings.psd1')
                $issues
                if ($issues) { $failed = $true }
            } else {
                'skip: PSScriptAnalyzer not installed'
            }
            if (Get-Module -ListAvailable Pester | Where-Object { $_.Version.Major -ge 5 }) {
                '== Invoke-Pester'
                $config = New-PesterConfiguration
                $config.Run.Path = $dir
                $config.Run.PassThru = $true
                $result = Invoke-Pester -Configuration $config
                if ($result.FailedCount) { $failed = $true }
            } else {
                'skip: Pester 5 not installed'
            }
        }
        if ($failed) { throw "check failed for $dir" }
        'all checks passed'
    }
    'shells' {
        if (-not $dir) { throw 'need <rank> <id>' }
        $file = if ($PSBoundParameters.ContainsKey('Kind')) { $Kind[0] } else { 'main.sh' }
        $script = Join-Path $dir $file
        if (-not (Test-Path $script -PathType Leaf)) { throw "no such script: $script" }
        foreach ($name in 'dash', 'bash', 'ksh', 'mksh', 'zsh', 'yash', 'busybox') {
            if (-not (Test-Tool $name)) { continue }
            $run = switch ($name) { 'busybox' { @('ash') } 'zsh' { @('--emulate', 'sh') } default { @() } }
            $encoding = [Console]::OutputEncoding
            [Console]::OutputEncoding = [Text.Encoding]::UTF8
            $out = & $name @run $script 2>&1
            [Console]::OutputEncoding = $encoding
            $status = if ($LASTEXITCODE) { "failed ($LASTEXITCODE)" } else { 'ok' }
            '{0,-8} {1}' -f $name, $status
            if ($status -ne 'ok') { $out | ForEach-Object { "    $_" } }
        }
    }
    'ls' {
        Get-ChildItem (Join-Path $root 'quests') -Directory | Get-ChildItem -Directory |
            ForEach-Object { 'quests/{0}/{1}' -f $_.Parent.Name, $_.Name } | Sort-Object
    }
    default { Get-Help $PSCommandPath -Detailed }
}
