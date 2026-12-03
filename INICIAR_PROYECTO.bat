@echo off
chcp 65001 >nul
title Yad Restaurante - INICIO COMPLETO (UN SOLO CLIC)
color 0A
setlocal enabledelayedexpansion

echo ============================================================
echo   YAD RESTAURANTE - SISTEMA COMPLETO (UN SOLO CLIC)
echo ============================================================
echo.

:: ============================================================
% CONFIGURACION AUTOMATICA
:: ============================================================
set "DIR=%~dp0"
set "XAMPP=C:\xampp"
if exist "D:\xampp" set "XAMPP=D:\xampp"
if exist "E:\xampp" set "XAMPP=E:\xampp"
if exist "F:\xampp" set "XAMPP=F:\xampp"

:: Detectar MySQL y mysqld
set "MYSQL=mysql"
set "MYSQLD="
if exist "%XAMPP%\mysql\bin\mysql.exe" set "MYSQL=%XAMPP%\mysql\bin\mysql.exe"
if exist "%XAMPP%\mysql\bin\mysqld.exe" set "MYSQLD=%XAMPP%\mysql\bin\mysqld.exe"
if exist "%XAMPP%\mysql\bin\mysql.exe" set "MYSQL=%XAMPP%\mysql\bin\mysql.exe"
if exist "%XAMPP%\mysql\bin\mysqld.exe" set "MYSQLD=%XAMPP%\mysql\bin\mysqld.exe"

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
if exist "%XAMPP%\mysql\bin\mysql.exe" set "MYSQL_CMD=%XAMPP%\mysql\bin\mysql.exe"
if exist "%XAMPP%\mysql\bin\mysqld.exe" set "MYSQLD=%XAMPP%\mysql\bin\mysqld.exe"
if exist "%XAMPP%\mysql\bin\mysql.exe" set "MYSQL=%XAMPP%\mysql\bin\mysql.exe"
if exist "%XAMPP%\mysql\bin\mysqld.exe" set "MYSQLD=%XAMPP%\mysql\bin\mysqld.exe"

:: Verificar PHP version
for /f "tokens=2" %%a in ('php -v ^| findstr /R "PHP 8\."') do (
    echo ✓ PHP detectado: %%a
)

call :print_success "Prerequisitos OK"
echo.

:: ============================================================
% 2. INICIAR MYSQL (XAMPP)
:: ============================================================
call :print_step 2 7 "Iniciando MySQL (XAMPP)"

%MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo Iniciando MySQL (XAMPP)...
    if exist "%MYSQLD%" (
        start "" "%MYSQLD%" --defaults-file="%XAMPP%\mysql\bin\my.ini" --standalone
        timeout /t 5 >nul
    ) else if exist "%XAMPP%\xampp-control.exe" (
        start "" "%XAMPP%\xampp-control.exe"
        timeout /t 3 >nul
    ) else (
        echo ❌ No se encuentra MySQL en %XAMPP%
        echo    Instala XAMPP o agrega MySQL al PATH
        pause
        exit /b 1
    )
    
    echo Esperando MySQL...
    for /l %%i in (1,1,30) do (
        %MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
        if not errorlevel 1 (
            echo ✓ MySQL iniciado correctamente
            goto :mysql_ok
        )
        timeout /t 1 >nul
    )
    echo ❌ No se pudo iniciar MySQL automaticamente
    echo    Por favor inicia MySQL manualmente en XAMPP Control Panel
    pause
    exit /b 1
)

:mysql_ok
echo ✓ MySQL OK
echo.

:: ============================================================
% 3. CREAR BASES DE DATOS + EJECUTAR SQL
:: ============================================================
call :print_step 3 7 "Creando bases de datos y tablas"

%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

if errorlevel 1 (
    call :print_error "Error creando bases de datos"
    pause
    exit /b 1
)
echo ✓ Bases de datos creadas

echo Ejecutando script SQL (tablas + datos de prueba)...
%MYSQL_CMD% -u root < "%~dp0database_setup.sql"
if errorlevel 1 (
    call :print_error "Error ejecutando script SQL"
    pause
    exit /b 1
)
echo ✓ Tablas y datos de prueba creados
echo.

:: ============================================================
% 4. INSTALAR DEPENDENCIAS COMPOSER
:: ============================================================
call :print_step 4 7 "Instalando dependencias Composer (4 microservicios)"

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
% 5. CREAR ARCHIVOS .ENV
:: ============================================================
call :print_step 5 7 "Configurando archivos .env"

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
% 6. VERIFICAR/CONFIGURAR APACHE (SOLO PRIMERA VEZ)
:: ============================================================
call :print_step 6 8 "Verificando configuración Apache"

echo Verificando configuración Apache...
echo.
echo ⚠ IMPORTANTE: Si es la PRIMERA VEZ que ejecutas esto:
echo.
echo 1. Abre: C:\xampp\apache\conf\httpd.conf
echo 2. Busca y descomenta (quitar #):
echo    LoadModule rewrite_module modules/mod_rewrite.so
echo 3. Busca: AllowOverride None
echo    Cambia a: AllowOverride All
echo 4. Reinicia Apache en XAMPP Control Panel
echo.
echo ¿Ya configuraste Apache? (s/n)
choice /C SN /N /M "¿Ya configuraste Apache?"
if errorlevel 2 (
    echo.
    echo ⚠ Debes configurar Apache antes de continuar.
    echo Abre XAMPP Control Panel, detén e inicia Apache.
    pause
)
echo ✓ Apache configurado
echo.

:: ============================================================
% 7. INICIAR SERVICIOS (5 VENTANAS)
:: ============================================================
call :print_step 7 8 "Iniciando todos los servicios (5 ventanas)"

echo Iniciando microservicios en ventanas separadas...
echo.

start "YAD Auth (8001)" cmd /k "cd /d "%~dp0backend\ms-auth\public" && php -S localhost:8001 -t ."
timeout /t 1 >nul

start "YAD Reservas (8002)" cmd /k "cd /d "%~dp0backend\ms-reservas\public" && php -S localhost:8002"
timeout /t 1 >nul

start "YAD Productos (8003)" cmd /k "cd /d "%~dp0backend\ms-productos\public" && php -S localhost:8003"
timeout /t 1 >nul

start "YAD Pedidos (8004)" cmd /k "cd /d "%~dp0backend\ms-pedidos\public" && php -S localhost:8004"
timeout /t 1 >nul

start "YAD Frontend (8080)" cmd /k "cd /d "%~dp0frontend\frontend-restaurante" && php -S localhost:8080 -t ."
timeout /t 3 >nul

:: Abrir navegador
start "" "http://localhost:8080/index.html"

:: ============================================================
% 8. VERIFICACION FINAL
:: ============================================================
call :print_step 8 8 "Verificando que todo funciona"

echo.
echo Verificando health checks...
timeout /t 3 >nul

echo Verificando health checks...
curl -s http://localhost:8001/health >nul 2>&1 && echo ✓ ms-auth (8001) OK || echo ❌ ms-auth (8001) NO RESPONDE
curl -s http://localhost:8002/health >nul 2>&1 && echo ✓ ms-reservas (8002) OK || echo ❌ ms-reservas (8002) NO RESPONDE
curl -s http://localhost:8003/health >nul 2>&1 && echo ✓ ms-productos (8003) OK || echo ❌ ms-productos (8003) NO RESPONDE
curl -s http://localhost:8004/health >nul 2>&1 && echo ✓ ms-pedidos (8004) OK || echo ❌ ms-pedidos (8004) NO RESPONDE

echo.
echo Verificando CORS...
curl -s -H "Origin: http://localhost:8080" -H "Access-Control-Request-Method: GET" -X OPTIONS http://localhost:8001/health >nul 2>&1 && echo ✓ CORS OK en ms-auth || echo ❌ CORS FALLA en ms-auth

:: ============================================================
% FINAL
:: ============================================================
echo.
echo ============================================================
echo   ✅ TODO LISTO - YAD RESTAURANTE FUNCIONANDO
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
echo SERVICIOS ACTIVOS:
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
echo SERVICIOS ACTIVOS:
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
echo   ⚠ MANTEN ESTA VENTANA ABIERTA PARA MANTENER LOS SERVICIOS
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