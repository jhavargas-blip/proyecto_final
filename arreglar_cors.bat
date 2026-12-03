@echo off
chcp 65001 >nul
setlocal
title Verificar CORS - Yad Restaurante
cd /d "%~dp0"

echo Verificando el registro CORS en los cuatro microservicios...

for %%S in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    if not exist "backend\%%S\app\Middleware\cors.php" (
        echo ERROR: Falta backend\%%S\app\Middleware\cors.php
        exit /b 1
    )
    findstr /i /c:"Middleware/cors.php" "backend\%%S\public\index.php" >nul
    if errorlevel 1 (
        echo ERROR: CORS no esta registrado correctamente en backend\%%S\public\index.php
        exit /b 1
    )
    findstr /i /c:"Middleware/cors.php" "backend\%%S\app\bootstrap.php" >nul
    if errorlevel 1 (
        echo ERROR: CORS no esta registrado correctamente en backend\%%S\app\bootstrap.php
        exit /b 1
    )
    echo OK: %%S
)

echo.
echo CORS esta configurado. No se modificaron archivos.
exit /b 0
