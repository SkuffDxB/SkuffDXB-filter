@echo off
chcp 65001 >nul
title SkuffDXB filter - publish to GitHub
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\publish.ps1"
echo.
pause
