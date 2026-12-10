#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: the PowerShell twin of ./q, for Windows and anywhere PowerShell 7 runs.
# Same commands, same files: switch between the two at any time.
#
#   ./q.ps1 new <rank> <id> [pg|sqlite|duckdb]   start a quest in playground.sql (the old playground is stashed first)
#   ./q.ps1 play [engine...]           run the playground on its engine, or on the engines named
#   ./q.ps1 save [-f]                  archive the playground to quests/<rank>/<id>.sql and reset it
#   ./q.ps1 load <rank>/<id>           copy an archived quest back into the playground
#   ./q.ps1 run <rank>/<id> [engine...]   run an archived quest without touching the playground
#   ./q.ps1 shell [engine]             open psql, sqlite3 or duckdb on the hunter database
#   ./q.ps1 reset <schema> [engine]    rebuild schemas/<schema> from its schema.sql and seed.sql
#   ./q.ps1 test                       run every archived quest on its engine, then cargo test in code/
#   ./q.ps1 list                       list archived quests
#   ./q.ps1 stash                      list stashed playgrounds (nothing is ever thrown away)
#
# PostgreSQL connects with $env:HUNTER_PG (default: dbname=hunter). SQLite and DuckDB use
# dbs/hunter.sqlite and dbs/hunter.duckdb. If ROADMAPS points to your clone of the
# roadmaps repository, `new` copies the quest brief into the playground header.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$argv = @($args)
$Play = 'playground.sql'
$Template = 'templates/playground.sql'
$Pg = if ($env:HUNTER_PG) { $env:HUNTER_PG } else { 'dbname=hunter' }
$RoadmapId = if ($env:ROADMAP_ID) { $env:ROADMAP_ID } else { 'rdb' }
$Engines = 'pg', 'sqlite', 'duckdb'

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

function Get-Header([string] $Field, [string] $Path) {  # value of a "-- Field:" line, or ''
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    $m = Select-String -LiteralPath $Path -Pattern "^-- ${Field}: *([^ ]*)" -CaseSensitive | Select-Object -First 1
    if ($m) { $m.Matches[0].Groups[1].Value } else { '' }
}

function Get-ArchivePath([string] $Quest) { "quests/$($Quest -replace '\.sql$', '').sql" }

function Save-Stash {  # keep a copy of the current playground unless it is pristine or already archived
    if (-not (Test-Path -LiteralPath $Play)) { return }
    if (Test-SameFile $Play $Template) { return }
    $q = Get-Header Quest $Play
    if ($q -and $q -ne 'none' -and (Test-SameFile $Play (Get-ArchivePath $q))) { return }
    New-Item -ItemType Directory -Force -Path .stash | Out-Null
    $name = if ($q) { $q -replace '/', '-' } else { 'none' }
    $dest = ".stash/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$name.sql"
    Copy-Item -LiteralPath $Play -Destination $dest
    "q: stashed the previous playground in $dest"
}

function Assert-Engine([string] $Engine) {
    if ($Engine -cnotin $Engines) { Die "unknown engine '$Engine' (use pg, sqlite or duckdb)" }
}

function Invoke-Sql([string] $Engine, [string] $File) {  # run a file and stop at the first error
    "q: $File on $Engine"
    switch ($Engine) {
        'pg'     { & psql -X -q -v ON_ERROR_STOP=1 -d $Pg -f $File }
        'sqlite' { Get-Content -LiteralPath $File -Raw | & sqlite3 -bail -header -box dbs/hunter.sqlite }
        'duckdb' { Get-Content -LiteralPath $File -Raw | & duckdb dbs/hunter.duckdb }
    }
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}

function Invoke-File([string] $File, [string[]] $Engine) {
    if (-not $Engine) {
        $e = Get-Header Engine $File
        $Engine = @(if ($e) { $e } else { 'pg' })
    }
    foreach ($e in $Engine) { Assert-Engine $e; Invoke-Sql $e $File }
}

$cmd = if ($argv.Count) { [string] $argv[0] } else { 'help' }
$rest = @($argv | Select-Object -Skip 1 | ForEach-Object { [string] $_ })
$first = if ($rest.Count) { $rest[0] } else { '' }

Push-Location -LiteralPath $PSScriptRoot
try {
    if (-not (Test-Path -LiteralPath $Play)) { Copy-Item -LiteralPath $Template -Destination $Play }

    switch -Exact ($cmd) {
        'new' {
            if ($rest.Count -lt 2) { Die 'usage: ./q.ps1 new <rank> <quest-id> [pg|sqlite|duckdb]' }
            $rank = $first.ToLower(); $id = $rest[1]; $eng = if ($rest.Count -ge 3) { $rest[2] } else { 'pg' }
            Assert-Engine $eng
            $archived = Get-ArchivePath "$rank/$id"
            if (Test-Path -LiteralPath $archived) { Die "$archived already exists. Use ./q.ps1 load $rank/$id" }
            Save-Stash
            $lines = @("-- Quest: $rank/$id", "-- Engine: $eng", "-- Started: $(Get-Date -Format 'yyyy-MM-dd')")
            $brief = @(Get-Brief $id)
            if ($brief.Count) { $lines += '--'; $lines += $brief | ForEach-Object { "-- $_" } }
            $lines += ''
            Write-Lines $Play $lines
            "q: playground ready for $rank/$id on $eng"
        }
        'play' {
            Invoke-File $Play $rest
        }
        'save' {
            $force = $first -eq '-f'
            $q = Get-Header Quest $Play
            if (-not $q -or $q -eq 'none') { Die "the playground has no '-- Quest: <rank>/<id>' header. Start quests with ./q.ps1 new" }
            $dest = Get-ArchivePath $q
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
            $src = Get-ArchivePath $first
            if (-not (Test-Path -LiteralPath $src)) { Die "no such quest: $src" }
            Save-Stash
            Copy-Item -LiteralPath $src -Destination $Play -Force
            "q: loaded $src into the playground"
        }
        'run' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 run <rank>/<id> [engine...]' }
            $src = Get-ArchivePath $first
            if (-not (Test-Path -LiteralPath $src)) { Die "no such quest: $src" }
            Invoke-File $src @($rest | Select-Object -Skip 1)
        }
        'shell' {
            $eng = if ($first) { $first } else { 'pg' }
            Assert-Engine $eng
            switch ($eng) {
                'pg'     { & psql -X -d $Pg }
                'sqlite' { & sqlite3 -header -box dbs/hunter.sqlite }
                'duckdb' { & duckdb dbs/hunter.duckdb }
            }
            exit $LASTEXITCODE
        }
        'reset' {
            if ($rest.Count -lt 1) { Die 'usage: ./q.ps1 reset <schema> [engine]' }
            $dir = "schemas/$first"; $eng = if ($rest.Count -ge 2) { $rest[1] } else { 'pg' }
            Assert-Engine $eng
            if (-not (Test-Path -LiteralPath "$dir/schema.sql")) { Die "no such file: $dir/schema.sql" }
            Invoke-Sql $eng "$dir/schema.sql"
            if (Test-Path -LiteralPath "$dir/seed.sql") { Invoke-Sql $eng "$dir/seed.sql" }
            "q: rebuilt $first on $eng"
        }
        'test' {
            $failed = 0
            $base = (Resolve-Path quests).ProviderPath
            $files = Get-ChildItem quests -Recurse -File -Filter '*.sql' |
                ForEach-Object { 'quests/' + ([IO.Path]::GetRelativePath($base, $_.FullName) -replace '\\', '/') } |
                Sort-Object -CaseSensitive
            foreach ($f in $files) {
                # A child pwsh keeps a failing file from ending this loop, like the subshell in ./q.
                & pwsh -NoProfile -File $PSCommandPath run ($f -replace '^quests/', '' -replace '\.sql$', '') *> $null
                if ($LASTEXITCODE) { "q: FAILED $f"; $failed++ }
            }
            if (Test-Path -LiteralPath code/Cargo.toml) {
                Push-Location code
                try { & cargo test --workspace -q; if ($LASTEXITCODE) { $failed++ } } finally { Pop-Location }
            }
            if ($failed) { Die "$failed failure(s)" }
            'q: all green'
        }
        'list' {
            if (Test-Path quests) {
                Get-ChildItem quests -Recurse -File -Filter '*.sql' |
                    ForEach-Object { [IO.Path]::GetRelativePath((Resolve-Path quests).ProviderPath, $_.FullName) -replace '\\', '/' -replace '\.sql$', '' } |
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
