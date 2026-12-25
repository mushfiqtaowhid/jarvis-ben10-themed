@echo off
title JARVIS ULTRIX (Auto Hardware Profile)
cd /d "%~dp0"
if exist "dist\v2\ItachiSpatial.exe" (
    start "" "dist\v2\ItachiSpatial.exe" %*
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "setup.ps1"
)
