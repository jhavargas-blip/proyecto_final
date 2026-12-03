@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\proyecto.ps1" -Mode Install
if errorlevel 1 (
    echo.
    echo La instalacion no se completo. Revisa los mensajes anteriores.
    pause
    exit /b 1
)
pause
