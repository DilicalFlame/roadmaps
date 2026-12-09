#!/usr/bin/env pwsh
# Build CATALOG.md and every PDF for this roadmap, the PowerShell twin of build.sh.
# Extra arguments go to `system.py build`, for example: ./build.ps1 --rank B
$python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
if (-not $python) { [Console]::Error.WriteLine('build: Python 3.11 or newer is needed'); exit 1 }
& $python (Join-Path $PSScriptRoot '../../system.py') build data-analytics @args
exit $LASTEXITCODE
