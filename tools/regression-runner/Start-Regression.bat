@echo off
title MAC1 Regression Runner
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0app\server.ps1"
if errorlevel 1 pause
