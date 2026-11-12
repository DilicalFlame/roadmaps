#Requires -Version 7.0
<#
.SYNOPSIS
    q: helper for the shell workspace on Windows (the same commands as ./q).
.EXAMPLE
    ./q.ps1 new e first-batch cmd ps1
.EXAMPLE
    ./q.ps1 check e first-batch
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)] [ValidateSet('new', 'check', 'ls', 'help')] [string] $Command = 'help',
    [Parameter(Position = 1)] [ValidateSet('E', 'D', 'C', 'B', 'A', 'S', 'N')] [string] $Rank,
    [Parameter(Position = 2)] [ValidatePattern('^[a-z0-9-]+$')] [string] $Id,
    [Parameter(Position = 3, ValueFromRemainingArguments)] [ValidateSet('sh', 'ps1', 'cmd')] [string[]] $Kind = @('ps1')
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

switch ($Command) {
    'new' {
        if (-not $dir) { throw 'need <rank> <id>' }
        if (Test-Path $dir) { throw "already exists: $dir" }
        New-Item -ItemType Directory -Path $dir | Out-Null
        foreach ($k in $Kind) {
            switch ($k) {
                'sh'  { Copy-Template 'main.sh'; Copy-Template 'main.bats' }
                'ps1' { Copy-Template 'main.ps1'; Copy-Template 'main.Tests.ps1' }
                'cmd' { Copy-Template 'main.cmd' "`r`n" }
            }
        }
        Copy-Template 'NOTES.md'
        if ($env:ROADMAPS -and (Test-Path (Join-Path $env:ROADMAPS 'system.py'))) {
            $brief = & python3 (Join-Path $env:ROADMAPS 'system.py') show shell $Id
            Add-Content (Join-Path $dir 'NOTES.md') -Value @('', '```text', $brief, '```')
        }
        "created $dir"
    }
    'check' {
        if (-not (Test-Path $dir)) { throw "no such quest: $dir" }
        $issues = Invoke-ScriptAnalyzer -Path $dir -Settings (Join-Path $root 'PSScriptAnalyzerSettings.psd1')
        $issues
        $config = New-PesterConfiguration
        $config.Run.Path = $dir
        $config.Run.PassThru = $true
        $result = Invoke-Pester -Configuration $config
        if ($issues -or $result.FailedCount) { throw "check failed for $dir" }
        'all checks passed'
    }
    'ls' {
        Get-ChildItem (Join-Path $root 'quests') -Directory | Get-ChildItem -Directory |
            ForEach-Object { '{0}/{1}' -f $_.Parent.Name, $_.Name } | Sort-Object
    }
    default { Get-Help $PSCommandPath -Detailed }
}
