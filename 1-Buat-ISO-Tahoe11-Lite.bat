@echo off
chcp 65001 >nul
title Tahoe11 Lite Builder - Buat ISO
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Meminta hak Administrator...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Build-Tahoe11Iso.ps1" %*
