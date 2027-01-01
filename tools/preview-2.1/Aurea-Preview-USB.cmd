@echo off
setlocal
rem Writes the Aurea OS Preview 2.1 installation image to a USB drive. Everything
rem on the chosen drive is erased. -ListOnly shows the USB drives, -WhatIf checks
rem the image and the chosen drive without writing.
title Aurea OS Preview 2.1 - USB drive
if /I "%~1"=="-ListOnly" goto run
if /I "%~1"=="-WhatIf" goto run
net session >nul 2>&1
if not errorlevel 1 goto run
echo Writing a USB drive needs administrator rights. Windows will ask for permission.
rem Hand the path over through the environment: it may contain spaces or parentheses.
set "AUREA_SELF=%~f0"
set "AUREA_ARGS=%*"
if "%~1"=="" (
    powershell.exe -NoProfile -Command "Start-Process -FilePath $env:AUREA_SELF -Verb RunAs"
) else (
    powershell.exe -NoProfile -Command "Start-Process -FilePath $env:AUREA_SELF -ArgumentList $env:AUREA_ARGS -Verb RunAs"
)
exit /b
:run
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0aurea-preview-usb.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
pause
exit /b %RC%
