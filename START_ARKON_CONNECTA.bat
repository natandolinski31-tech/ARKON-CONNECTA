@echo off
chcp 65001 >nul
title ARKON CONNECTA
echo ================================
echo        ARKON CONNECTA
echo ================================
echo.
set /p SERVER=Adres serwera (IP lub domena): 
if "%SERVER%"=="" (echo Nie podano adresu. & pause & exit /b 1)
set /p PORT=Port TCP NetherNet (domyslnie 19132): 
if "%PORT%"=="" set PORT=19132
echo.
echo Uruchamiam sprawdzanie...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -Server "%SERVER%" -Port %PORT%
echo.
pause
