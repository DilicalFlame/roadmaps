#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: shortcut for the Ruby script q in PowerShell, the twin of ./q. Same commands:
#   ./q.ps1 new e install-ruby
& ruby (Join-Path $PSScriptRoot 'q') @args
exit $LASTEXITCODE
