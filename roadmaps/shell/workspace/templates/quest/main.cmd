@echo off
rem @ID@: replace this skeleton with what the quest asks for.
setlocal EnableExtensions DisableDelayedExpansion

if /i "%~1"=="/?" goto :usage
if /i "%~1"=="-h" goto :usage

echo Hello from @ID@, first argument: "%~1"
exit /b 0

:usage
echo Usage: %~nx0 [/?] [args...]
exit /b 0
