@echo off
chcp 65001 >nul
title SkuffDXB filter - install
echo.
echo   Installing SkuffDXB filter with sounds into the game folder... / Ставлю фильтр со звуками в папку игры...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\install.ps1"
echo.
pause
