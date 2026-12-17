@echo off
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-proxy.ps1"
if errorlevel 1 (echo Instalacja nie powiodla sie.& pause & exit /b 1)
echo Proxy gotowe.
pause
