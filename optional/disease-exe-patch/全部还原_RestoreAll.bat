@echo off
chcp 65001 >nul
echo 将把 Application-steam-x64.exe 还原为装本补丁之前的状态。
echo 注意：如果之后又装过其它 exe 补丁，它们也会被一起还原。
choice /c YN /m "继续"
if errorlevel 2 exit /b
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DiseasePatcher.ps1" -Restore
echo.
pause
