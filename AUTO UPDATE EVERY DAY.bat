@echo off
chcp 65001 >nul
title SkuffDXB filter - daily auto update
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\daily-game-update.ps1" -Register
echo.
pause
