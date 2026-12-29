@echo off
setlocal
title Start AureaOS in QEMU
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0aurea-install-vm.ps1" %*
set "RC=%ERRORLEVEL%"
if "%~1"=="" if not "%RC%"=="0" pause
exit /b %RC%
