#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: shortcut for q.py in PowerShell, the twin of ./q. Same commands:
#   ./q.ps1 new e install-python
# Uses the project's .venv when there is one, else py (Windows) or python3.
$venv = @('.venv/Scripts/python.exe', '.venv/bin/python') | ForEach-Object { Join-Path $PSScriptRoot $_ } |
    Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
$python = if ($venv) { $venv } else {
    Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
}
if (-not $python) { [Console]::Error.WriteLine('q: no Python found: install it or create .venv'); exit 1 }
& $python (Join-Path $PSScriptRoot 'q.py') @args
exit $LASTEXITCODE
