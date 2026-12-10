#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id>      start a quest in playground.c (the old playground is stashed first)
#   ./q.ps1 save [-f]            archive playground.c to quests/<rank>/<id>.c and reset it
#   ./q.ps1 load <rank>/<id>     copy an archived quest back into playground.c
#   ./q.ps1 flash [<rank>/<id>]  build and flash the playground or an archived quest (needs BOARD)
#   ./q.ps1 host [<rank>/<id>]   build and run the playground or an archived quest on the PC
#   ./q.ps1 project <id>         create projects/<id>/ for a dungeon, raid or boss
#   ./q.ps1 list                 list archived quests
#   ./q.ps1 stash                list stashed playgrounds (nothing is ever thrown away)
#
# If ROADMAPS points to your clone of the roadmaps repository, `new` copies the
# quest brief into the playground header:  $env:ROADMAPS = "$HOME/src/roadmaps"

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$Play = 'playground.c'
$Template = 'templates/playground.c'
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'embedded' }

function Die([string] $Message) { [Console]::Error.WriteLine("q: $Message"); exit 1 }

function Show-Help {
    foreach ($line in Get-Content -LiteralPath $PSCommandPath | Select-Object -Skip 2) {
        if (-not $line.StartsWith('#')) { break }
        $line -replace '^# ?', ''
    }
}

function Test-SameFile([string] $A, [string] $B) {  # like cmp -s
    if (-not (Test-Path -LiteralPath $A -PathType Leaf) -or -not (Test-Path -LiteralPath $B -PathType Leaf)) { return $false }
    (Get-FileHash -LiteralPath $A).Hash -eq (Get-FileHash -LiteralPath $B).Hash
}

function Write-Lines([string] $Path, [object[]] $Lines) {  # UTF-8 with LF endings, like the sh version
    Set-Content -LiteralPath $Path -Value ((@($Lines) -join "`n") + "`n") -NoNewline
}

function Skip-Through([string[]] $Lines, [string] $Pattern) {  # like sed '1,/pattern/d'
    for ($i = 1; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match $Pattern) { return $Lines | Select-Object -Skip ($i + 1) }
    }
}

function Get-Brief([string] $Id) {  # the quest brief from system.py show, or nothing
    $system = if ($env:ROADMAPS) { Join-Path $env:ROADMAPS 'system.py' }
    if (-not $system -or -not (Test-Path -LiteralPath $system)) { return }
    $python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
    if (-not $python) { return }
    $saved = $env:NO_COLOR, $env:PYTHONUTF8, [Console]::OutputEncoding
    try {
        $env:NO_COLOR = '1'; $env:PYTHONUTF8 = '1'
        [Console]::OutputEncoding = [Text.Encoding]::UTF8
        & $python $system show $RoadmapId $Id 2>$null
    } catch {
    } finally {
        $env:NO_COLOR, $env:PYTHONUTF8, [Console]::OutputEncoding = $saved
    }
}

function Get-QuestOf([string] $Path) {  # rank/id from the "Quest:" header line, or ''
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    $m = Select-String -LiteralPath $Path -Pattern '^ \* Quest: *([^ ]*)' -CaseSensitive | Select-Object -First 1
    if ($m) { $m.Matches[0].Groups[1].Value } else { '' }
}

function Save-Stash {  # keep a copy of the current playground unless it is pristine or already archived
    if (-not (Test-Path -LiteralPath $Play)) { return }
    if (Test-SameFile $Play $Template) { return }
    $q = Get-QuestOf $Play
    if ($q -and $q -ne 'none' -and (Test-SameFile $Play "quests/$q.c")) { return }
    New-Item -ItemType Directory -Force -Path .stash | Out-Null
    $name = if ($q) { $q -replace '/', '-' } else { 'none' }
    $dest = ".stash/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$name.c"
    Copy-Item -LiteralPath $Play -Destination $dest
    "q: stashed the previous playground in $dest"
}

function Get-Source([string] $Quest) {  # playground.c, or the archived quest named by $Quest
    if (-not $Quest) {
        if (-not (Test-Path -LiteralPath $Play)) { Copy-Item -LiteralPath $Template -Destination $Play }
        return $Play
    }
    $f = "quests/$($Quest -replace '\.c$', '').c"
    if (-not (Test-Path -LiteralPath $f)) { Die "no such quest: $f" }
    $f
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)
$first = if ($rest.Count) { [string] $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -ne 2) { Die 'usage: ./q.ps1 new <rank> <quest-id>   (for example: ./q.ps1 new d systick-registers)' }
            $rank = $first.ToLower(); $id = [string] $rest[1]
            if (Test-Path -LiteralPath "quests/$rank/$id.c") { Die "quests/$rank/$id.c already exists. Use ./q.ps1 load $rank/$id" }
            Save-Stash
            $lines = @('/*', " * Quest: $rank/$id", " * Started: $(Get-Date -Format 'yyyy-MM-dd')")
            $brief = @(Get-Brief $id)
            if ($brief.Count) { $lines += ' *'; $lines += $brief | ForEach-Object { " * $_" } }
            $lines += ' */'
            $lines += Skip-Through @(Get-Content -LiteralPath $Template) '\*/'
            Write-Lines $Play $lines
            "q: playground ready for $rank/$id"
        }
        'save' {
            $force = $first -eq '-f'
            if (-not (Test-Path -LiteralPath $Play)) { Die 'no playground.c to save' }
            $q = Get-QuestOf $Play
            if (-not $q -or $q -eq 'none') { Die "playground.c has no 'Quest: <rank>/<id>' header. Start quests with ./q.ps1 new" }
            $dest = "quests/$q.c"
            if ((Test-Path -LiteralPath $dest) -and -not $force -and -not (Test-SameFile $Play $dest)) {
                Die "$dest exists and differs. Use ./q.ps1 save -f to overwrite it"
            }
            New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
            Copy-Item -LiteralPath $Play -Destination $dest -Force
            Copy-Item -LiteralPath $Template -Destination $Play -Force
            "q: saved $dest and reset the playground"
            "q: next: git add $dest && git commit -m `"Clear quest $q`""
        }
        'load' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 load <rank>/<id>' }
            $src = Get-Source $first
            Save-Stash
            Copy-Item -LiteralPath $src -Destination $Play -Force
            "q: loaded $src into playground.c"
        }
        'flash' {
            $src = Get-Source $first
            & make --no-print-directory flash "Q=$src"
            exit $LASTEXITCODE
        }
        'host' {
            $src = Get-Source $first
            & make --no-print-directory host "Q=$src"
            exit $LASTEXITCODE
        }
        'project' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 project <quest-id>' }
            if (Test-Path -LiteralPath "projects/$first") { Die "projects/$first already exists" }
            New-Item -ItemType Directory -Force -Path "projects/$first/src", "projects/$first/notes" | Out-Null
            Write-Lines "projects/$first/README.md" @("# $first", '', 'Brief, wiring, captures and results for this project.')
            "q: created projects/$first (give it its own Makefile or CMake build that uses ../../lib)"
        }
        'list' {
            if (Test-Path quests) {
                Get-ChildItem quests -Recurse -File -Filter '*.c' |
                    ForEach-Object { [IO.Path]::GetRelativePath((Resolve-Path quests).ProviderPath, $_.FullName) -replace '\\', '/' -replace '\.c$', '' } |
                    Sort-Object -CaseSensitive
            }
        }
        'stash' {
            $items = @(Get-ChildItem -LiteralPath .stash -Force -ErrorAction Ignore)
            if ($items.Count) { $items.Name | Sort-Object -CaseSensitive } else { 'q: stash is empty' }
        }
        default { Show-Help }
    }
} finally {
    Pop-Location
}
