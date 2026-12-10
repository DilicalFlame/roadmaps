#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id> [sol|ts|py|none]   start a quest in playground/ (default sol; the old playground is stashed)
#   ./q.ps1 save [-f]              archive the playground to quests/<rank>/<id>/ and empty it
#   ./q.ps1 load <rank>/<id>       copy an archived quest back into the playground to keep working on it
#   ./q.ps1 run <rank>/<id> [args...]   run an archived quest without touching the playground
#   ./q.ps1 play [args...]         run the playground: forge tests, then main.ts or main.py if present
#   ./q.ps1 test [flags...]        run every contract test: hunter library, archived quests and playground
#   ./q.ps1 project <id> [forge|cargo|npm]   create a project for a dungeon, raid or boss in projects/<id>
#   ./q.ps1 list                   list archived quests
#   ./q.ps1 stash                  list stashed playgrounds (nothing is ever thrown away)
#
# If ROADMAPS points to your clone of the roadmaps repository, `new` writes the
# quest brief to playground/QUEST.md:  $env:ROADMAPS = "$HOME/src/roadmaps"

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$Play = 'playground'
$Template = 'templates'
$Archive = 'quests'
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'web3' }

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

function Get-Tree([string] $Root) {  # relative paths of every file under Root, sorted
    $base = (Resolve-Path -LiteralPath $Root).ProviderPath
    Get-ChildItem -LiteralPath $base -Recurse -File -Force |
        ForEach-Object { [IO.Path]::GetRelativePath($base, $_.FullName) -replace '\\', '/' } |
        Sort-Object -CaseSensitive
}

function Test-SameTree([string] $A, [string] $B) {  # like diff -r: the same files with the same bytes
    if (-not (Test-Path -LiteralPath $A -PathType Container) -or -not (Test-Path -LiteralPath $B -PathType Container)) { return $false }
    $files = @(Get-Tree $A)
    if (($files -join "`n") -cne (@(Get-Tree $B) -join "`n")) { return $false }
    foreach ($f in $files) { if (-not (Test-SameFile "$A/$f" "$B/$f")) { return $false } }
    $true
}

function Copy-Tree([string] $From, [string] $To) {  # like cp -R From/. To/
    New-Item -ItemType Directory -Force -Path $To | Out-Null
    Get-ChildItem -LiteralPath $From -Force | Copy-Item -Destination $To -Recurse -Force
}

function Write-Lines([string] $Path, [object[]] $Lines) {  # UTF-8 with LF endings, like the sh version
    Set-Content -LiteralPath $Path -Value ((@($Lines) -join "`n") + "`n") -NoNewline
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

function Get-QuestOf([string] $Dir) {  # rank/id from the .quest file of a folder, or ''
    if (-not (Test-Path -LiteralPath "$Dir/.quest" -PathType Leaf)) { return '' }
    $line = Get-Content -LiteralPath "$Dir/.quest" -TotalCount 1
    if ($line) { $line } else { '' }
}

function ConvertTo-Camel([string] $Id) {  # counter-contract -> CounterContract
    -join ($Id -split '-' | ForEach-Object { if ($_) { $_.Substring(0, 1).ToUpper() + $_.Substring(1) } })
}

function Test-Empty { -not (Test-Path -LiteralPath $Play) -or -not (Get-ChildItem -LiteralPath $Play -Force | Select-Object -First 1) }

function Save-Stash {  # keep a copy of the playground unless it is empty or identical to its archive
    if (Test-Empty) { return }
    $q = Get-QuestOf $Play
    if ($q -and (Test-SameTree $Play "$Archive/$q")) { return }
    $name = if ($q) { $q -replace '/', '-' } else { 'none' }
    $dest = ".stash/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$name"
    Copy-Tree $Play $dest
    "q: stashed the previous playground in $dest"
}

function Clear-Playground {
    New-Item -ItemType Directory -Force -Path $Play | Out-Null
    Get-ChildItem -LiteralPath $Play -Force | Remove-Item -Recurse -Force
}

function Test-HasTests([string] $Dir) {
    [bool] (Get-ChildItem -LiteralPath $Dir -Recurse -File -Filter '*.t.sol' -ErrorAction Ignore | Select-Object -First 1)
}

function Invoke-Forge([string] $TestDir, [object[]] $Arguments) {  # forge test, limited to one folder when given
    $saved = $env:FOUNDRY_TEST
    try {
        if ($TestDir) { $env:FOUNDRY_TEST = $TestDir }
        & forge test @Arguments
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
    } finally {
        $env:FOUNDRY_TEST = $saved
    }
}

function Invoke-Runner([string] $Dir, [object[]] $Arguments) {  # run whatever a quest folder holds
    $ran = $false
    if (Test-HasTests $Dir) { Invoke-Forge $Dir $Arguments; $ran = $true }
    if (Test-Path -LiteralPath "$Dir/main.ts") {
        & npx tsx "$Dir/main.ts" @Arguments
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        $ran = $true
    }
    if (Test-Path -LiteralPath "$Dir/main.py") {
        $python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
        if (-not $python) { Die 'no python on PATH' }
        & $python "$Dir/main.py" @Arguments
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        $ran = $true
    }
    if (-not $ran) { Die "nothing to run in ${Dir}: add a *.t.sol test, main.ts or main.py" }
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)
$first = if ($rest.Count) { [string] $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -lt 2) { Die 'usage: ./q.ps1 new <rank> <quest-id> [sol|ts|py|none]   (for example: ./q.ps1 new e counter-contract)' }
            $rank = $first.ToLower(); $id = [string] $rest[1]; $kind = if ($rest.Count -ge 3) { [string] $rest[2] } else { 'sol' }
            if (Test-Path -LiteralPath "$Archive/$rank/$id" -PathType Container) { Die "$Archive/$rank/$id already exists. Use ./q.ps1 load $rank/$id" }
            Save-Stash
            Clear-Playground
            Write-Lines "$Play/.quest" @("$rank/$id")
            $name = ConvertTo-Camel $id
            switch -Exact ($kind) {
                'sol' {
                    Write-Lines "$Play/$name.sol" @(Get-Content -LiteralPath "$Template/Quest.sol" | ForEach-Object { $_ -creplace 'Quest', $name })
                    Write-Lines "$Play/$name.t.sol" @(Get-Content -LiteralPath "$Template/Quest.t.sol" |
                        ForEach-Object { $_ -creplace 'Quest', $name -creplace 'quest', 'target' })
                }
                'ts' { Copy-Item -LiteralPath "$Template/main.ts" -Destination "$Play/main.ts" }
                'py' { Write-Lines "$Play/main.py" @("`"`"`"Quest $rank/$id`"`"`"", '', 'print("ready")') }
                'none' { }
                default { Die "unknown kind ${kind}: use sol, ts, py or none" }
            }
            $lines = @("# Quest $rank/$id", '', "Started $(Get-Date -Format 'yyyy-MM-dd').")
            if ($env:ROADMAPS -and (Test-Path -LiteralPath (Join-Path $env:ROADMAPS 'system.py'))) {
                $lines += '', '```'
                $lines += @(Get-Brief $id)
                $lines += '```'
            }
            Write-Lines "$Play/QUEST.md" $lines
            "q: playground ready for $rank/$id"
        }
        'save' {
            $force = $first -eq '-f'
            $q = Get-QuestOf $Play
            if (-not $q) { Die 'the playground has no .quest file. Start quests with ./q.ps1 new' }
            $dest = "$Archive/$q"
            if ((Test-Path -LiteralPath $dest -PathType Container) -and -not $force -and -not (Test-SameTree $Play $dest)) {
                Die "$dest exists and differs. Use ./q.ps1 save -f to overwrite it"
            }
            Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction Ignore
            Copy-Tree $Play $dest
            Clear-Playground
            "q: saved $dest and emptied the playground"
            "q: next: git add $dest && git commit -m `"Clear quest $q`""
        }
        'load' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 load <rank>/<id>' }
            $src = "$Archive/$first"
            if (-not (Test-Path -LiteralPath $src -PathType Container)) { Die "no such quest: $src" }
            Save-Stash
            Clear-Playground
            Copy-Tree $src $Play
            "q: loaded $src into the playground"
        }
        'run' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 run <rank>/<id> [args...]' }
            $src = "$Archive/$first"
            if (-not (Test-Path -LiteralPath $src -PathType Container)) { Die "no such quest: $src" }
            Invoke-Runner $src @($rest | Select-Object -Skip 1)
        }
        'play' {
            if (Test-Empty) { Die 'the playground is empty. Start a quest with ./q.ps1 new' }
            Invoke-Runner $Play $rest
        }
        'test' {
            Invoke-Forge '' $rest
            if (Test-HasTests $Archive) { Invoke-Forge $Archive $rest }
            if ((Test-Path -LiteralPath $Play -PathType Container) -and (Test-HasTests $Play)) { Invoke-Forge $Play $rest }
        }
        'project' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 project <quest-id> [forge|cargo|npm]' }
            $dir = "projects/$first"; $kind = if ($rest.Count -ge 2) { [string] $rest[1] } else { 'forge' }
            if (Test-Path -LiteralPath $dir) { Die "$dir already exists" }
            switch -Exact ($kind) {
                'forge' { & forge init --no-git $dir > $null }
                'cargo' { & cargo new --vcs none $dir > $null }
                'npm' {
                    New-Item -ItemType Directory -Force -Path $dir | Out-Null
                    Push-Location -LiteralPath $dir
                    try { & npm init -y > $null } finally { Pop-Location }
                }
                default { Die "unknown project kind ${kind}: use forge, cargo or npm" }
            }
            if ($LASTEXITCODE) { exit $LASTEXITCODE }
            "q: created $kind project $dir"
        }
        'list' {
            if (Test-Path -LiteralPath $Archive) {
                Get-Tree $Archive | Where-Object { $_ -cmatch '(^|/)\.quest$' } |
                    ForEach-Object { $_ -replace '/?\.quest$', '' } | Sort-Object -CaseSensitive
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
