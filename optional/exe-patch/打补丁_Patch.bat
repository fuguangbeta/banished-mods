@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ExePatcher.ps1" -Action menu %*
echo.
pause