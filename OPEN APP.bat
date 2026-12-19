@echo off
chcp 65001 >nul
title Лут-фильтр PoE2 — закрой это окно, чтобы выключить программу
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0engine\server.ps1"
if errorlevel 1 pause
