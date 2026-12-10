#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time. Quests still
# run on Linux: play, run, vm and kernel need a Linux machine (or WSL2) with sh.
#
#   ./q.ps1 new <rank> <id> [sh|c|module|bpf|none]   start a quest in playground/ (default sh; the old playground is stashed)
#   ./q.ps1 play [args...]         run the playground: make if there is a Makefile, then run.sh if present
#   ./q.ps1 save [-f]              archive the playground to quests/<rank>/<id>/ and empty it
#   ./q.ps1 load <rank>/<id>       copy an archived quest back into the playground to keep working on it
#   ./q.ps1 run <rank>/<id> [args...]   run an archived quest without touching the playground
#   ./q.ps1 test                   shellcheck every script and run the toolkit tests (bats) if the tools exist
#   ./q.ps1 project <id>           create projects/<id> for a dungeon, raid or boss
#   ./q.ps1 vm <command> [name]    lab VMs, see lab/lab.sh (up, ssh, down, rm, list)
#   ./q.ps1 kernel [build|boot]    build or boot the kernel tree in $KSRC (default ~/src/linux) for quick tests
#   ./q.ps1 list                   list archived quests
#   ./q.ps1 stash                  list stashed playgrounds (nothing is ever thrown away)
#
# If ROADMAPS points to your clone of the roadmaps repository, `new` writes the
# quest brief to playground/NOTES.md:  $env:ROADMAPS = "$HOME/src/roadmaps"

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$Play = 'playground'
$Template = 'templates'
$Archive = 'quests'
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'linux' }
$Ksrc = if ($env:KSRC) { $env:KSRC } else { Join-Path $HOME 'src/linux' }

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

function Get-QuestOf([string] $Dir) {  # rank/id from the .quest file of a folder, or ''
    if (-not (Test-Path -LiteralPath "$Dir/.quest" -PathType Leaf)) { return '' }
    $line = Get-Content -LiteralPath "$Dir/.quest" -TotalCount 1
    if ($line) { $line } else { '' }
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

function Invoke-Runner([string] $Dir, [object[]] $Arguments) {  # build and run whatever a quest folder holds
    $ran = $false
    if (Test-Path -LiteralPath "$Dir/Makefile") {
        & make -C $Dir "KSRC=$Ksrc"
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        $ran = $true
    }
    if (Test-Path -LiteralPath "$Dir/run.sh") {
        Push-Location -LiteralPath $Dir
        try { & sh ./run.sh @Arguments } finally { Pop-Location }
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        $ran = $true
    }
    if (-not $ran) { Die "nothing to run in ${Dir}: add a Makefile or run.sh" }
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1)
$first = if ($rest.Count) { [string] $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -lt 2) { Die 'usage: ./q.ps1 new <rank> <quest-id> [sh|c|module|bpf|none]   (for example: ./q.ps1 new e lab-vm-install)' }
            $rank = $first.ToLower(); $id = [string] $rest[1]; $kind = if ($rest.Count -ge 3) { [string] $rest[2] } else { 'sh' }
            if (Test-Path -LiteralPath "$Archive/$rank/$id" -PathType Container) { Die "$Archive/$rank/$id already exists. Use ./q.ps1 load $rank/$id" }
            if ($kind -cnotin 'sh', 'c', 'module', 'bpf', 'none') { Die "unknown kind ${kind}: use sh, c, module, bpf or none" }
            Save-Stash
            Clear-Playground
            Write-Lines "$Play/.quest" @("$rank/$id")
            if ($kind -ne 'none') { Copy-Tree "$Template/$kind" $Play }
            if ($kind -eq 'module') {
                $mod = $id -replace '-', '_'
                Write-Lines "$Play/Kbuild" @(Get-Content -LiteralPath "$Template/module/Kbuild" | ForEach-Object { $_ -creplace 'QUEST', $mod })
                Move-Item -LiteralPath "$Play/module.c" -Destination "$Play/$mod.c" -Force
            }
            $lines = @("# Quest $rank/$id", '', "Started $(Get-Date -Format 'yyyy-MM-dd').")
            if ($env:ROADMAPS -and (Test-Path -LiteralPath (Join-Path $env:ROADMAPS 'system.py'))) {
                $lines += '', '```'
                $lines += @(Get-Brief $id)
                $lines += '```'
            }
            $lines += ''
            $lines += Skip-Through @(Get-Content -LiteralPath "$Template/NOTES.md") '^---$'
            Write-Lines "$Play/NOTES.md" $lines
            "q: playground ready for $rank/$id"
        }
        'play' {
            if (Test-Empty) { Die 'the playground is empty. Start a quest with ./q.ps1 new' }
            Invoke-Runner $Play $rest
        }
        'save' {
            $force = $first -eq '-f'
            $q = Get-QuestOf $Play
            if (-not $q) { Die 'the playground has no .quest file. Start quests with ./q.ps1 new' }
            if (Test-Path -LiteralPath "$Play/Makefile") { & make -C $Play "KSRC=$Ksrc" clean *> $null }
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
        'test' {
            if (Get-Command shellcheck -ErrorAction Ignore) {
                $scripts = @(@('toolkit', 'lab', $Archive, $Play) | Where-Object { Test-Path -LiteralPath $_ } |
                    ForEach-Object { Get-ChildItem -LiteralPath $_ -Recurse -File -Filter '*.sh' } | ForEach-Object FullName)
                if ($scripts.Count) {
                    & shellcheck @scripts
                    if ($LASTEXITCODE) { exit $LASTEXITCODE }
                }
                & shellcheck q
                if ($LASTEXITCODE) { exit $LASTEXITCODE }
            } else {
                'q: shellcheck not installed, skipping lint'
            }
            if ((Get-Command bats -ErrorAction Ignore) -and (Test-Path toolkit/tests/*.bats)) {
                & bats toolkit/tests
                exit $LASTEXITCODE
            }
        }
        'project' {
            if ($rest.Count -ne 1) { Die 'usage: ./q.ps1 project <quest-id>' }
            $dir = "projects/$first"
            if (Test-Path -LiteralPath $dir) { Die "$dir already exists" }
            New-Item -ItemType Directory -Force -Path $dir | Out-Null
            Write-Lines "$dir/README.md" @("# $first", '', 'Goal:', '', 'Design:', '', 'How to run:', '', 'What I learned:')
            "q: created $dir"
        }
        'vm' {
            & sh lab/lab.sh @rest
            exit $LASTEXITCODE
        }
        'kernel' {
            if (-not (Test-Path -LiteralPath $Ksrc -PathType Container)) { Die "no kernel tree at ${Ksrc}: clone one or set KSRC" }
            $action = if ($first) { $first } else { 'boot' }
            switch -Exact ($action) {
                'build' { & make -C $Ksrc "-j$([Environment]::ProcessorCount)" }
                'boot' {
                    if (Get-Command vng -ErrorAction Ignore) {
                        Push-Location -LiteralPath $Ksrc
                        try { & vng } finally { Pop-Location }
                    } else {
                        & qemu-system-x86_64 -enable-kvm -m 2G -nographic `
                            -kernel "$Ksrc/arch/x86/boot/bzImage" -append 'console=ttyS0 panic=-1' -no-reboot
                    }
                }
                default { Die 'usage: ./q.ps1 kernel [build|boot]' }
            }
            exit $LASTEXITCODE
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
