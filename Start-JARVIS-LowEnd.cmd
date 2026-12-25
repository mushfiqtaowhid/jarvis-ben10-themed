@echo off
title JARVIS ULTRIX (Low-End / Safe Mode)
cd /d "%~dp0"
if exist "dist\v2\ItachiSpatial.exe" (
    start "" "dist\v2\ItachiSpatial.exe" --low --warp %*
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "setup.ps1" -Tier low
)
