#!/usr/bin/env pwsh
# Print every warning, overfull box and undefined reference in the lab's logs.
# Exits with status 1 when anything is found, so CI fails on new warnings.
# The PowerShell twin of check-logs.sh: scripts/check-logs.ps1 [quests]
$root = if ($args.Count) { $args[0] } else { 'quests' }
$found = 0
$logs = Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.log' -ErrorAction Ignore |
    Where-Object { ($_.FullName -replace '\\', '/') -like '*/build/*' } | Sort-Object FullName
foreach ($log in $logs) {
    $hits = @(Select-String -LiteralPath $log.FullName -Pattern 'Warning|Overfull|Underfull|undefined' -CaseSensitive)
    if ($hits.Count) {
        $found = 1
        "== $([IO.Path]::GetRelativePath((Get-Location).Path, $log.FullName) -replace '\\', '/')"
        $hits | ForEach-Object { '{0}:{1}' -f $_.LineNumber, $_.Line }
    }
}
exit $found
