@echo off
chcp 65001 >nul
title SkuffDXB filter - update prices from poe.ninja
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\update-prices.ps1"
echo.
pause
