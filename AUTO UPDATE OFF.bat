@echo off
chcp 65001 >nul
title SkuffDXB filter - turn auto update off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\daily-game-update.ps1" -Remove
echo.
pause
