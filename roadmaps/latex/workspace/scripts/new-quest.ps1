#!/usr/bin/env pwsh
# Start a quest from the template: scripts/new-quest.ps1 <track> <quest-id>
# The PowerShell twin of new-quest.sh. Run it from the root of the lab.
$ErrorActionPreference = 'Stop'
if ($args.Count -ne 2) { [Console]::Error.WriteLine("usage: $PSCommandPath <track> <quest-id>"); exit 2 }
$dir = "quests/$($args[0])/$($args[1])"
if (Test-Path -LiteralPath $dir) { [Console]::Error.WriteLine("$dir already exists"); exit 1 }
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$lines = Get-Content -LiteralPath templates/quest/main.tex
$lines = foreach ($line in $lines) {  # like sed s/QUEST-ID/<id>/: the first match on each line
    $i = $line.IndexOf('QUEST-ID')
    if ($i -ge 0) { $line.Substring(0, $i) + $args[1] + $line.Substring($i + 8) } else { $line }
}
Set-Content -LiteralPath "$dir/main.tex" -Value (($lines -join "`n") + "`n") -NoNewline
"created $dir/main.tex"
