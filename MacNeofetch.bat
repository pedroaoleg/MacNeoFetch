@echo off
set "WACOS=%LOCALAPPDATA%\Programs\WacOS\bin\WacOSTerminal.exe"

if exist "%WACOS%" (
    start "" "%WACOS%" --executar "%~dp0MacNeofetch.ps1"
    exit /b
)

where WacOSTerminal.exe >nul 2>&1
if %errorlevel% equ 0 (
    start "" WacOSTerminal.exe --executar "%~dp0MacNeofetch.ps1"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0MacNeofetch.ps1"
