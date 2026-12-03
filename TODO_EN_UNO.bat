@echo off
chcp 65001 >nul
setlocal
title Yad Restaurante - Primera instalacion
cd /d "%~dp0"

echo Primera instalacion: configura dependencias y bases de datos.
echo Antes de continuar, inicia MySQL en XAMPP.
pause

call "%~dp0install_all.bat"
if errorlevel 1 exit /b 1

call "%~dp0start_all.bat"
exit /b %errorlevel%
