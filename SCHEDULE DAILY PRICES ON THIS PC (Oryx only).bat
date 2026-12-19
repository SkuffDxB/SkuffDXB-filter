@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\schedule-on-this-pc.ps1"
echo.
pause
