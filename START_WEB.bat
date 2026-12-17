@echo off
chcp 65001 >nul
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (echo Zainstaluj Node.js 20 lub nowszy: https://nodejs.org/& pause & exit /b 1)
if not exist "bin\nethernet-proxy.exe" (echo Najpierw uruchom setup-proxy.bat.& pause & exit /b 1)
start "" http://127.0.0.1:4173
node server.js
pause
