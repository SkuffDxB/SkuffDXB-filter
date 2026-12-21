@echo off
chcp 65001 >nul
title SkuffDXB filter - auto update every 6 hours
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\daily-game-update.ps1" -Register
echo.
pause
