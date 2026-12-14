@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DiseasePatcher.ps1" -Status
echo.
pause
