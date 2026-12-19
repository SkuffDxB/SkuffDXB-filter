@echo off
chcp 65001 >nul
title SkuffDXB filter - update
echo.
echo   Downloading the latest SkuffDXB filter from GitHub and installing it... / Качаю свежую версию с GitHub и ставлю в игру...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\update.ps1"
echo.
pause
