@echo off
setlocal
rem Starts Aurea OS Preview 2.1 in QEMU. The first run starts the installer,
rem later runs start the installed virtual disk. Options are passed through to
rem aurea-preview-vm.ps1, for example:  Aurea-Preview-VM.cmd -WhatIf
title Aurea OS Preview 2.1 - virtual machine
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0aurea-preview-vm.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%
