#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id>      start a quest in playground/ (the old playground is stashed first)
#   ./q.ps1 save [-f]            archive the playground to quests/<rank>/<id>/ and reset it
#   ./q.ps1 load <rank>/<id>     copy an archived quest back into the playground to keep working on it
#   ./q.ps1 run <rank>/<id> [args...]   run an archived quest without touching the playground
#   ./q.ps1 play [args...]       run playground/main.dart
#   ./q.ps1 test [args...]       format check, analyze, and test everything: playground, quests, lib and projects
#   ./q.ps1 project <id> [--flutter]   create a package (or Flutter app) for a dungeon, raid or boss in projects/
#   ./q.ps1 list                 list archived quests
#   ./q.ps1 stash                list stashed playgrounds (nothing is ever thrown away)
#
# If ROADMAPS points to your clone of the roadmaps repository, `new` copies the
# quest brief into the playground header:  $env:ROADMAPS = "$HOME/src/roadmaps"

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$Play = 'playground'
$Template = 'templates'
$Archive = 'quests'
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'dart' }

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

function Clear-Folder([string] $Path) {  # like find Path -mindepth 1 -delete
    Get-ChildItem -LiteralPath $Path -Force | Remove-Item -Recurse -Force
}

function Write-Lines([string] $Path, [object[]] $Lines) {  # UTF-8 with LF endings, like the sh version
    Set-Content -LiteralPath $Path -Value ((@($Lines) -join "`n") + "`n") -NoNewline
}

function Add-Lines([string] $Path, [object[]] $Lines) {  # append with LF endings
    Add-Content -LiteralPath $Path -Value ((@($Lines) -join "`n") + "`n") -NoNewline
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

function Get-QuestOf([string] $Dir) {  # rank/id from the "// Quest:" header line of main.dart, or ''
    if (-not (Test-Path -LiteralPath "$Dir/main.dart" -PathType Leaf)) { return '' }
    $m = Select-String -LiteralPath "$Dir/main.dart" -Pattern '^// Quest: *([^ ]*)' -CaseSensitive | Select-Object -First 1
    if ($m) { $m.Matches[0].Groups[1].Value } else { '' }
}

function Test-Pristine {  # true when the playground holds only the untouched template
    if (-not (Test-SameFile "$Play/main.dart" "$Template/main.dart")) { return $false }
    if (@(Get-ChildItem -LiteralPath $Play -Force | Where-Object Name -cnotin 'main.dart', 'main_test.dart').Count) { return $false }
    -not (Test-Path -LiteralPath "$Play/main_test.dart") -or (Test-SameFile "$Play/main_test.dart" "$Template/main_test.dart")
}

function Reset-Playground {  # empty the playground and put the template back
    Clear-Folder $Play
    Copy-Item -LiteralPath "$Template/main.dart", "$Template/main_test.dart" -Destination $Play
}

function Save-Stash {  # keep a copy of the current playground unless it is pristine or already archived
    if (-not (Test-Path -LiteralPath "$Play/main.dart")) { return }
    if (Test-Pristine) { return }
    $q = Get-QuestOf $Play
    if ($q -and $q -ne 'none' -and (Test-SameTree $Play "$Archive/$q")) { return }
    $name = if ($q) { $q -replace '/', '-' } else { 'none' }
    $dest = ".stash/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$name"
    Copy-Tree $Play $dest
    "q: stashed the previous playground in $dest"
}

function Test-Flutter([string] $Pubspec) {  # true when a pubspec depends on the Flutter SDK
    (Test-Path -LiteralPath $Pubspec) -and [bool] (Select-String -LiteralPath $Pubspec -Pattern 'sdk: flutter' -SimpleMatch -Quiet)
}

function Invoke-Pub {  # dart pub, or flutter pub once a Flutter app joined the workspace
    $flutter = @(Get-ChildItem projects -Directory -ErrorAction Ignore | Where-Object { Test-Flutter "$($_.FullName)/pubspec.yaml" }).Count
    if ($flutter) { & flutter pub @args } else { & dart pub @args }
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}

function Test-HasTests([string] $Dir) {
    (Test-Path -LiteralPath $Dir -PathType Container) -and
        [bool] (Get-ChildItem -LiteralPath $Dir -Recurse -File -Filter '*_test.dart' | Select-Object -First 1)
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)
$first = if ($rest.Count) { [string] $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path $Play | Out-Null
    if (-not (Test-Path -LiteralPath "$Play/main.dart")) { Copy-Item -LiteralPath "$Template/main.dart" -Destination "$Play/main.dart" }

    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -ne 2) { Die 'usage: ./q.ps1 new <rank> <quest-id>   (for example: ./q.ps1 new e hello-dart)' }
            $rank = $first.ToLower(); $id = [string] $rest[1]
            if (Test-Path -LiteralPath "$Archive/$rank/$id" -PathType Container) { Die "$Archive/$rank/$id already exists. Use ./q.ps1 load $rank/$id" }
            Save-Stash
            Reset-Playground
            $lines = @("// Quest: $rank/$id", "// Started: $(Get-Date -Format 'yyyy-MM-dd')")
            $brief = @(Get-Brief $id)
            if ($brief.Count) { $lines += '//'; $lines += $brief | ForEach-Object { "// $_" -replace ' *$', '' } }
            $lines += ''
            $lines += Skip-Through @(Get-Content -LiteralPath "$Template/main.dart") '^$'
            Write-Lines "$Play/main.dart" $lines
            "q: playground ready for $rank/$id"
        }
        'save' {
            $force = $first -eq '-f'
            $q = Get-QuestOf $Play
            if (-not $q -or $q -eq 'none') { Die "the playground has no '// Quest: <rank>/<id>' header. Start quests with ./q.ps1 new" }
            $dest = "$Archive/$q"
            if ((Test-Path -LiteralPath $dest -PathType Container) -and -not $force -and -not (Test-SameTree $Play $dest)) {
                Die "$dest exists and differs. Use ./q.ps1 save -f to overwrite it"
            }
            Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction Ignore
            Copy-Tree $Play $dest
            Reset-Playground
            "q: saved $dest and reset the playground"
            "q: next: git add $dest && git commit -m `"Clear quest $q`""
        }
        'load' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 load <rank>/<id>' }
            $src = "$Archive/$first"
            if (-not (Test-Path -LiteralPath $src -PathType Container)) { Die "no such quest: $src" }
            Save-Stash
            Clear-Folder $Play
            Copy-Tree $src $Play
            "q: loaded $src into the playground"
        }
        'run' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 run <rank>/<id> [args...]' }
            $src = "$Archive/$first"
            if (-not (Test-Path -LiteralPath "$src/main.dart")) { Die "no such quest: $src" }
            & dart run "$src/main.dart" @($rest | Select-Object -Skip 1)
            exit $LASTEXITCODE
        }
        'play' {
            & dart run "$Play/main.dart" @rest
            exit $LASTEXITCODE
        }
        'test' {
            & dart format --output=none --set-exit-if-changed lib test $Play $Archive projects
            if ($LASTEXITCODE) { exit $LASTEXITCODE }
            & dart analyze --fatal-infos
            if ($LASTEXITCODE) { exit $LASTEXITCODE }
            $dirs = @(@('test', $Play, $Archive) | Where-Object { Test-HasTests $_ })
            if ($dirs.Count) {
                & dart test @rest @dirs
                if ($LASTEXITCODE) { exit $LASTEXITCODE }
            }
            foreach ($p in Get-ChildItem projects -Directory -ErrorAction Ignore) {
                if (-not (Test-Path -LiteralPath "$($p.FullName)/pubspec.yaml") -or -not (Test-HasTests "$($p.FullName)/test")) { continue }
                Push-Location -LiteralPath $p.FullName
                try {
                    if (Test-Flutter 'pubspec.yaml') { & flutter test @rest } else { & dart test @rest }
                    if ($LASTEXITCODE) { exit $LASTEXITCODE }
                } finally { Pop-Location }
            }
        }
        'project' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 project <quest-id> [--flutter]' }
            $name = $first -replace '-', '_'
            $dir = "projects/$name"
            if (Test-Path -LiteralPath $dir) { Die "$dir already exists" }
            if ($rest.Count -ge 2 -and $rest[1] -eq '--flutter') {
                & flutter create --no-pub --project-name $name $dir *> $null
            } else {
                & dart create --no-pub -t console $dir *> $null
            }
            if ($LASTEXITCODE) { exit $LASTEXITCODE }
            Add-Lines "$dir/pubspec.yaml" @('', 'resolution: workspace')
            Write-Lines "$dir/analysis_options.yaml" @('include: ../../analysis_options.yaml')
            if (-not (Select-String -LiteralPath pubspec.yaml -Pattern '^workspace:' -Quiet)) { Add-Lines pubspec.yaml @('', 'workspace:') }
            Add-Lines pubspec.yaml @("  - $dir")
            Invoke-Pub get
            "q: created $dir and added it to the workspace"
        }
        'list' {
            if (Test-Path -LiteralPath $Archive) {
                Get-Tree $Archive | Where-Object { $_ -cmatch '(^|/)main\.dart$' } |
                    ForEach-Object { $_ -replace '/?main\.dart$', '' } | Sort-Object -CaseSensitive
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
