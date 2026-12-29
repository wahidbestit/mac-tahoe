@echo off
chcp 65001 >nul
title Tahoe11 Lite - Terapkan di Windows Sekarang
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Meminta hak Administrator ^(untuk restore point^)...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Apply-Now.ps1" %*
