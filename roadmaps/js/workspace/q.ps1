#!/usr/bin/env pwsh
#Requires -Version 7.0
# q.ps1: shortcut for tools/q.mjs in PowerShell, the twin of ./q. Same commands:
#   ./q.ps1 new e install-node-and-editor
& node (Join-Path $PSScriptRoot 'tools/q.mjs') @args
exit $LASTEXITCODE
