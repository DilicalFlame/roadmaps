#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id>      start a quest in playground/ (the old playground is stashed first)
#   ./q.ps1 save [-f]            archive the playground to quests/<rank>/<id>/ and reset it
#   ./q.ps1 load <rank>/<id>     copy an archived quest back into the playground to keep working on it
#   ./q.ps1 run <rank>/<id> [args...]   run an archived quest without touching the playground
#   ./q.ps1 play [args...]       build and run the playground (stdin, args and exit code work as usual)
#   ./q.ps1 test [args...]       compile and test everything: hunter, playground, quests and projects
#   ./q.ps1 project <id>         create a Gradle project for a dungeon, raid or boss in projects/<id>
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
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'java' }
$OnWindows = $IsWindows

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

function Get-Tree([string] $Root) {  # relative paths of every file under Root outside build/ folders, sorted
    $base = (Resolve-Path -LiteralPath $Root).ProviderPath
    Get-ChildItem -LiteralPath $base -Recurse -File -Force |
        ForEach-Object { [IO.Path]::GetRelativePath($base, $_.FullName) -replace '\\', '/' } |
        Where-Object { 'build' -cnotin ($_ -split '/') } |
        Sort-Object -CaseSensitive
}

function Test-SameTree([string] $A, [string] $B) {  # like diff -r -x build: the same files with the same bytes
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

function Invoke-Gradle {  # the wrapper when present, else a gradle on PATH
    $wrapper = if ($OnWindows) { './gradlew.bat' } else { './gradlew' }
    if (Test-Path -LiteralPath $wrapper) { & $wrapper @args } else { & gradle @args }
}

function Get-QuestOf([string] $Dir) {  # rank/id from the "// Quest:" header line of src/Main.java, or ''
    if (-not (Test-Path -LiteralPath "$Dir/src/Main.java" -PathType Leaf)) { return '' }
    $m = Select-String -LiteralPath "$Dir/src/Main.java" -Pattern '^// Quest: *([^ ]*)' -CaseSensitive | Select-Object -First 1
    if ($m) { $m.Matches[0].Groups[1].Value } else { '' }
}

function Reset-Playground {  # empty the playground and put the template back
    Clear-Folder $Play
    Copy-Tree $Template $Play
}

function Save-Stash {  # keep a copy of the current playground unless it is pristine or already archived
    if (-not (Test-Path -LiteralPath "$Play/src/Main.java")) { return }
    if (Test-SameTree $Play $Template) { return }
    $q = Get-QuestOf $Play
    if ($q -and $q -ne 'none' -and (Test-SameTree $Play "$Archive/$q")) { return }
    $name = if ($q) { $q -replace '/', '-' } else { 'none' }
    $dest = ".stash/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$name"
    Copy-Tree $Play $dest
    Remove-Item -LiteralPath "$dest/build" -Recurse -Force -ErrorAction Ignore
    "q: stashed the previous playground in $dest"
}

function Start-Project([string] $GradlePath, [string] $Dir, [object[]] $Arguments) {  # build, then run with args
    $name = Split-Path -Leaf $Dir
    Invoke-Gradle -q --console=plain "${GradlePath}:installDist"
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
    $launcher = if ($OnWindows) { "$Dir/build/install/$name/bin/$name.bat" } else { "$Dir/build/install/$name/bin/$name" }
    & $launcher @Arguments
    exit $LASTEXITCODE
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)
$first = if ($rest.Count) { [string] $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    # Gradle needs the playground project to exist, so a fresh clone gets the template.
    if (-not (Test-Path -LiteralPath "$Play/src/Main.java")) { Copy-Tree $Template $Play }

    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -ne 2) { Die 'usage: ./q.ps1 new <rank> <quest-id>   (for example: ./q.ps1 new e hello-javac)' }
            $rank = $first.ToLower(); $id = [string] $rest[1]
            if (Test-Path -LiteralPath "$Archive/$rank/$id" -PathType Container) { Die "$Archive/$rank/$id already exists. Use ./q.ps1 load $rank/$id" }
            Save-Stash
            Reset-Playground
            $lines = @("// Quest: $rank/$id", "// Started: $(Get-Date -Format 'yyyy-MM-dd')")
            $brief = @(Get-Brief $id)
            if ($brief.Count) { $lines += '//'; $lines += $brief | ForEach-Object { "// $_" } }
            $lines += ''
            $lines += Skip-Through @(Get-Content -LiteralPath "$Template/src/Main.java") '^$'
            Write-Lines "$Play/src/Main.java" $lines
            "q: playground ready for $rank/$id"
        }
        'save' {
            $force = $first -eq '-f'
            $q = Get-QuestOf $Play
            if (-not $q -or $q -eq 'none') { Die "src/Main.java has no '// Quest: <rank>/<id>' header. Start quests with ./q.ps1 new" }
            $dest = "$Archive/$q"
            if ((Test-Path -LiteralPath $dest -PathType Container) -and -not $force -and -not (Test-SameTree $Play $dest)) {
                Die "$dest exists and differs. Use ./q.ps1 save -f to overwrite it"
            }
            Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction Ignore
            Copy-Tree $Play $dest
            Remove-Item -LiteralPath "$dest/build" -Recurse -Force -ErrorAction Ignore
            Reset-Playground
            "q: saved $dest and reset the playground"
            "q: next: git add $dest && git commit -m `"Clear quest java/$($q.Substring($q.IndexOf('/') + 1))`""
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
            if (-not (Test-Path -LiteralPath $src -PathType Container)) { Die "no such quest: $src" }
            Start-Project ":$($src -replace '/', ':')" $src @($rest | Select-Object -Skip 1)
        }
        'play' {
            Start-Project ":$Play" $Play $rest
        }
        'test' {
            Invoke-Gradle --console=plain test @rest
            exit $LASTEXITCODE
        }
        'project' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 project <quest-id>' }
            $dir = "projects/$first"
            if (Test-Path -LiteralPath $dir) { Die "$dir already exists" }
            New-Item -ItemType Directory -Force -Path "$dir/src/main/java", "$dir/src/test/java" | Out-Null
            Write-Lines "$dir/build.gradle.kts" @(
                "// ${first}: a dungeon, raid or boss. Add dependencies here; compiler and test"
                '// settings come from the root build.gradle.kts.'
                'plugins { application }'
                ''
                'dependencies {'
                '    implementation(project(":hunter"))'
                '}'
                ''
                'application { mainClass = "Main" }'
            )
            $main = @("// Project: $first", '') + @(Skip-Through @(Get-Content -LiteralPath "$Template/src/Main.java") '^$')
            Write-Lines "$dir/src/main/java/Main.java" $main
            Copy-Item -LiteralPath "$Template/test/MainTest.java" -Destination "$dir/src/test/java/"
            "q: created $dir, run it with: gradle :projects:${first}:run"
        }
        'list' {
            if (Test-Path -LiteralPath $Archive) {
                Get-Tree $Archive | Where-Object { $_ -cmatch '/src/Main\.java$' } |
                    ForEach-Object { $_ -replace '/src/Main\.java$', '' } | Sort-Object -CaseSensitive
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
