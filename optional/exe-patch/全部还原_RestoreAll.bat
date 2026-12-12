@echo off
cd /d "%~dp0"
echo This will undo ALL exe patches and restore the original bytes.
choice /C YN /M "Continue"
if errorlevel 2 goto end
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ExePatcher.ps1" -Action restoreall %*
:end
echo.
pause