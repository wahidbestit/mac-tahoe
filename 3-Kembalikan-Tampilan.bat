@echo off
chcp 65001 >nul
title Tahoe11 Lite - Kembalikan Tampilan
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Undo-Theme.ps1" %*
