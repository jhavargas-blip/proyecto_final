@echo off
chcp 65001 >nul
title Yad Restaurante - LEVANTAR TODO (UN CLIC)
color 0A
setlocal enabledelayedexpansion

echo ============================================================
echo   YAD RESTAURANTE - LEVANTAR TODO (UN CLIC)
echo ============================================================
echo.

:: ============================================================
% CONFIGURACION AUTOMATICA
:: ============================================================
set "DIR=%~dp0"
set "XAMPP=C:\xampp"
if exist "D:\xampp" set "XAMPP=D:\xampp"
if exist "E:\xampp" set "XAMPP=E:\xampp"

:: Detectar mysql
set "MYSQL=mysql"
if exist "%XAMPP%\mysql\bin\mysql.exe" set "MYSQL=%XAMPP%\mysql\bin\mysql.exe"
if exist "%XAMPP%\mysql\bin\mysqld.exe" set "MYSQLD=%XAMPP%\mysql\bin\mysqld.exe"

:: ============================================================
:: 1. VERIFICAR REQUISITOS
:: ============================================================
echo [1/6] Verificando requisitos...
where php >nul 2>&1 || (echo ❌ PHP no en PATH & pause & exit /b 1)
where composer >nul 2>&1 || (echo ❌ Composer no en PATH & pause & exit /b 1)
where mysql >nul 2>&1 || if exist "%MYSQL%" (set "MYSQL=%MYSQL%") else if exist "%MYSQLD%" (set "MYSQL=%XAMPP%\mysql\bin\mysql.exe") else (echo ❌ MySQL no encontrado & pause & exit /b 1)
echo ✓ Requisitos OK

:: ============================================================
% 1. INICIAR MYSQL (XAMPP)
:: ============================================================
echo.
echo [1/6] Iniciando MySQL...
%MYSQL% -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo Iniciando MySQL (XAMPP)...
    if exist "%MYSQLD%" (
        start "" "%MYSQLD%" --defaults-file="%XAMPP%\mysql\bin\my.ini" --standalone
        timeout /t 5 >nul
    ) else if exist "%XAMPP%\xampp-control.exe" (
        start "" "%XAMPP%\xampp-control.exe"
        timeout /t 3 >nul
    )
    echo Esperando MySQL...
    for /l %%i in (1,1,30) do (
        mysql -u root -e "SELECT 1;" >nul 2>&1
        if not errorlevel 1 (echo ✓ MySQL listo & goto :mysql_ok)
        timeout /t 1 >nul
    )
    echo ❌ MySQL no inicia & pause & exit /b 1
:mysql_ok
echo ✓ MySQL OK

:: ============================================================
% CREAR BASES DE DATOS + EJECUTAR SQL
:: ============================================================
echo.
echo [2/6] Configurando Base de Datos...
mysql -u root -e "CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -e "CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -e "CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -e "CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root < "%~dp0database_setup.sql"
echo ✓ Base de datos lista

:: ============================================================
% COMPOSER INSTALL
:: ============================================================
echo.
echo [3/6] Instalando dependencias...
for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    echo Instalando %%s...
    cd /d "%~dp0backend\%%s"
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
    if errorlevel 1 echo ❌ Error en %%s & pause & exit /b 1
    echo ✓ %%s
)
cd /d "%~dp0"
echo ✓ Dependencias listas

:: ============================================================
% CREAR .ENV
:: ============================================================
for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    if not exist "backend\%%s\.env" (
        if exist "backend\%%s\.env.example" copy "backend\%%s\.env.example" "backend\%%s\.env" >nul
    )
)

:: ============================================================
% INICIAR TODO (5 VENTANAS)
:: ============================================================
echo.
echo [4/4] Iniciando todos los servicios...
echo.

start "YAD Auth (8001)" cmd /k "cd /d "%~dp0backend\ms-auth\public" && php -S localhost:8001"
timeout /t 1 >nul
start "YAD Reservas (8002)" cmd /k "cd /d "%~dp0backend\ms-reservas\public" && php -S localhost:8002"
timeout /t 1 >nul
start "YAD Productos (8003)" cmd /k "cd /d "%~dp0backend\ms-productos\public" && php -S localhost:8003"
timeout /t 1 >nul
start "YAD Pedidos (8004)" cmd /k "cd /d "%~dp0backend\ms-pedidos\public" && php -S localhost:8004"
timeout /t 1 >nul
start "YAD Frontend (8080)" cmd /k "cd /d "%~dp0frontend\frontend-restaurante" && php -S localhost:8080"
timeout /t 3 >nul

start "" "http://localhost:8080/index.html"

echo.
echo ============================================================
echo  ✅ TODO LISTO - YAD RESTAURANTE FUNCIONANDO
echo ============================================================
echo.
echo ACCESO:
echo   Login:     http://localhost:8080/index.html
echo   Dashboard: http://localhost:8080/dashboard.html
echo.
echo CREDENCIALES:
echo   Admin:     admin / admin123
echo   Empleado:  empleado / empleado123
echo.
echo SERVICIOS:
echo   [8001] Auth      - http://localhost:8001/health
echo   [8002] Reservas  - http://localhost:8002/health
echo   [8003] Productos - http://localhost:8003/health
echo   [8004] Pedidos   - http://localhost:8004/health
echo   [8080] Frontend  - http://localhost:8080
echo.
echo CREDENCIALES:
echo   Admin:     admin / admin123
echo   Empleado:  empleado / empleado123
echo.
echo SERVICIOS:
echo   [8001] Auth      - http://localhost:8001/health
echo   [8002] Reservas  - http://localhost:8002/health
echo   [8003] Productos - http://localhost:8003/health
echo   [8004] Pedidos   - http://localhost:8004/health
echo   [8080] Frontend  - http://localhost:8080
echo.
echo CREDENCIALES:
echo   Admin:     admin / admin123
echo   Empleado:  empleado / empleado123
echo.
echo ============================================================
echo  ⚠ MANTEN ESTA VENTANA ABIERTA PARA MANTENER LOS SERVICIOS
echo ============================================================
pause