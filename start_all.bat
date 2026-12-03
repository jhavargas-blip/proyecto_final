@echo off
chcp 65001 >nul
title Yad Restaurante - Inicio Automatico Completo
color 0A

setlocal enabledelayedexpansion

echo ============================================================
echo   YAD RESTAURANTE - INICIO AUTOMATICO COMPLETO
echo   Inicia TODO: BD, Microservicios, Frontend
echo ============================================================
echo.

:: ============================================================
% CONFIGURACION
:: ============================================================
set "PROJECT_DIR=%~dp0"
set "XAMPP_PATH=C:\xampp"
set "PHP_PATH=php"
set "MYSQL_CMD=mysql"
set "COMPOSER=composer"
set "OPEN_BROWSER=1"

:: Detectar XAMPP
if exist "C:\xampp" set "XAMPP_PATH=C:\xampp"
if exist "D:\xampp" set "XAMPP_PATH=D:\xampp"
if exist "E:\xampp" set "XAMPP_PATH=E:\xampp"

:: ============================================================
% FUNCIONES AUXILIARES
:: ============================================================
:print_step
echo.
echo ============================================================
echo [%1/%2] %3
echo ============================================================
goto :eof

:check_cmd
where %1 >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ %1 no encontrado en PATH
    exit /b 1
)
exit /b 0

:print_success
echo ✓ %1
goto :eof

:print_error
echo ❌ %1
pause
exit /b 1

:print_warning
echo ⚠ %1
goto :eof

:print_info
echo   %1
goto :eof

:wait_mysql
set "attempts=0"
:wait_loop
%MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
if not errorlevel 1 (
    echo ✓ MySQL listo
    goto :eof
)
set /a attempts+=1
if !attempts! geq 30 (
    echo ❌ Timeout esperando MySQL
    exit /b 1
)
timeout /t 1 >nul
goto :wait_loop

:: ============================================================
% INICIO
:: ============================================================
echo Iniciando Yad Restaurante - Sistema Completo
echo.

:: ============================================================
% 1. VERIFICAR REQUISITOS
:: ============================================================
call :print_step 1 7 "Verificando requisitos"

call :check_cmd php
php -v | findstr /R "PHP 8\." >nul
if errorlevel 1 (
    echo ⚠ PHP version antigua detectada (se recomienda 8.0+)
)

call :check_cmd composer
call :check_cmd mysql

:: Detectar MySQL en XAMPP
set "MYSQL_CMD=mysql"
if exist "%XAMPP_PATH%\mysql\bin\mysql.exe" set "MYSQL_CMD=%XAMPP_PATH%\mysql\bin\mysql.exe"
if exist "%XAMPP_PATH%\mysql\bin\mysql.exe" set "MYSQL_CMD=%XAMPP_PATH%\mysql\bin\mysql.exe"

:: Verificar PHP version
for /f "tokens=2" %%a in ('php -v ^| findstr /R "PHP 8\."') do (
    echo ✓ PHP detectado: %%a
)

call :print_success "Prerequisitos OK"
echo.

:: ============================================================
% INICIAR MYSQL (XAMPP)
:: ============================================================
call :print_step 2 7 "Verificando/Iniciando MySQL (XAMPP)"

%MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo MySQL no responde. Intentando iniciar via XAMPP...
    
    if exist "%XAMPP_PATH%\mysql\bin\mysqld.exe" (
        echo Iniciando MySQL via XAMPP...
        start "" "%XAMPP_PATH%\mysql\bin\mysqld.exe" --defaults-file="%XAMPP_PATH%\mysql\bin\my.ini" --standalone
        timeout /t 5 >nul
    ) else if exist "%XAMPP_PATH%\xampp-control.exe" (
        echo Intentando via XAMPP Control Panel...
        start "" "%XAMPP_PATH%\xampp-control.exe"
        timeout /t 3 >nul
    ) else (
        echo ❌ No se encuentra MySQL en %XAMPP_PATH%
        echo    Instala XAMPP o agrega MySQL al PATH
        pause
        exit /b 1
    )
    
    echo Esperando a que MySQL inicie...
    for /l %%i in (1,1,30) do (
        %MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
        if not errorlevel 1 (
            echo ✓ MySQL iniciado correctamente
            goto :mysql_ok
        )
        timeout /t 1 >nul
    )
    echo ❌ Timeout esperando MySQL
    pause
    exit /b 1
)

:mysql_ok
echo ✓ MySQL corriendo
echo.

:: ============================================================
% CREAR BASES DE DATOS
:: ============================================================
call :print_step 3 7 "Creando/Verificando bases de datos"

%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

if errorlevel 1 (
    call :print_error "Error creando bases de datos"
    pause
    exit /b 1
)
echo ✓ Bases de datos creadas/verificadas
echo.

:: ============================================================
% EJECUTAR SCRIPT SQL
:: ============================================================
call :print_step 4 7 "Ejecutando script SQL (tablas + datos)"

if not exist "%~dp0database_setup.sql" (
    echo ❌ No se encuentra database_setup.sql
    pause
    exit /b 1
)

mysql -u root < "%~dp0database_setup.sql"
if errorlevel 1 (
    echo ❌ Error ejecutando script SQL
    pause
    exit /b 1
)
echo ✓ Tablas y datos de prueba creados
echo.

:: ============================================================
% INSTALAR DEPENDENCIAS COMPOSER
:: ============================================================
call :print_step 5 7 "Instalando dependencias Composer (4 microservicios)"

for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    echo Instalando %%s...
    cd /d "%~dp0backend\%%s"
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
    if errorlevel 1 (
        echo ❌ Error en %%s
        pause
        exit /b 1
    )
    echo ✓ %%s
)
cd /d "%~dp0"
echo.
echo ✓ Todas las dependencias instaladas
echo.

:: ============================================================
% CREAR ARCHIVOS .ENV
:: ============================================================
call :print_step 6 7 "Configurando archivos .env"

for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    if not exist "backend\%%s\.env" (
        if exist "backend\%%s\.env.example" (
            copy "backend\%%s\.env.example" "backend\%%s\.env" >nul
            echo ✓ backend\%%s\.env creado
        ) else (
            echo ⚠ No se encuentra .env.example para %%s
        )
    ) else (
        echo ⚠ backend\%%s\.env ya existe
    )
)
echo.

:: ============================================================
% INICIAR SERVIDORES
:: ============================================================
call :print_step 7 7 "Iniciando todos los servidores (5 ventanas)"

echo Iniciando microservicios en ventanas separadas...
echo.

start "YAD - ms-auth (8001)" cmd /k "cd /d "%~dp0backend\ms-auth\public" && php -S localhost:8001"
timeout /t 1 >nul

start "YAD - ms-reservas (8002)" cmd /k "cd /d "%~dp0backend\ms-reservas\public" && php -S localhost:8002"
timeout /t 1 >nul

start "YAD - ms-productos (8003)" cmd /k "cd /d "%~dp0backend\ms-productos\public" && php -S localhost:8003"
timeout /t 1 >nul

start "YAD - ms-pedidos (8004)" cmd /k "cd /d "%~dp0backend\ms-pedidos\public" && php -S localhost:8004"
timeout /t 1 >nul

start "YAD - Frontend (8080)" cmd /k "cd /d "%~dp0frontend\frontend-restaurante" && php -S localhost:8080"
timeout /t 2 >nul

:: Abrir navegador
if %OPEN_BROWSER%==1 (
    timeout /t 3 >nul
    start "" "http://localhost:8080/index.html"
)

:: ============================================================
% FINAL
:: ============================================================
echo.
echo ============================================================
echo   ✅ TODO INICIADO CORRECTAMENTE
echo ============================================================
echo.
echo SERVICIOS ACTIVOS:
echo   [8001] ms-auth      - http://localhost:8001/health
echo   [8002] ms-reservas - http://localhost:8002/health
echo   [8003] ms-productos - http://localhost:8003/health
echo   [8004] ms-pedidos  - http://localhost:8004/health
echo   [8080] Frontend     - http://localhost:8080
echo.
echo ACCESO:
echo   Login:     http://localhost:8080/index.html
echo   Dashboard: http://localhost:8080/dashboard.html
echo.
echo CREDENCIALES:
echo   Admin:     admin / admin123
echo   Empleado:  empleado / empleado123
echo.
echo HEALTH CHECKS:
echo   curl http://localhost:8001/health
echo   curl http://localhost:8002/health
echo   curl http://localhost:8004/health
echo   curl http://localhost:8004/health
echo.
echo ============================================================
echo   ⚠ MANTEN ESTA VENTANA ABIERTA - CIERRALA PARA DETENER TODO
echo ============================================================
echo.
echo Presiona Ctrl+C para detener todos los servicios...
pause

:: ============================================================
% FUNCIONES AUXILIARES
:: ============================================================
:check_cmd
where %1 >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ %1 no encontrado en PATH
    exit /b 1
)
exit /b 0

:print_step
echo.
echo ============================================================
echo [%1/%2] %3
echo ============================================================
goto :eof

:print_success
echo ✓ %1
goto :eof

:print_warning
echo ⚠ %1
goto :eof

:print_error
echo ❌ %1
pause
exit /b 1

:print_info
echo   %1
goto :eof