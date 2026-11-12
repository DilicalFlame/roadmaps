#Requires -Version 7.0
<#
.SYNOPSIS
    @ID@: replace this skeleton with what the quest asks for.
.EXAMPLE
    ./main.ps1 -Name Hunter
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Position = 0)]
    [string] $Name = 'Hunter'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

Write-Verbose "starting @ID@"
[pscustomobject]@{
    Quest = '@ID@'
    Name  = $Name
}
