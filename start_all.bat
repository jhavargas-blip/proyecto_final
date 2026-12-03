@echo off
chcp 65001 >nul
setlocal
title Yad Restaurante - Iniciar servicios

set "ROOT=%~dp0"
if not defined XAMPP_HOME (
    for %%D in (C D E) do if not defined XAMPP_HOME if exist "%%D:\xampp\php\php.exe" set "XAMPP_HOME=%%D:\xampp"
)
if defined XAMPP_HOME set "PATH=%XAMPP_HOME%\php;%PATH%"

where php.exe >nul 2>&1
if errorlevel 1 goto :php_missing
where composer.bat >nul 2>&1
if errorlevel 1 where composer.exe >nul 2>&1
if errorlevel 1 goto :composer_missing

set "CURL_AVAILABLE=1"
where curl.exe >nul 2>&1
if errorlevel 1 set "CURL_AVAILABLE=0"

echo Preparando configuracion y dependencias...
for %%S in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    call :prepare_service %%S
    if errorlevel 1 goto :failed
)

call :find_mysql
if not errorlevel 1 (
    "%MYSQL_CMD%" -u root -e "SELECT 1;" >nul 2>&1
    if errorlevel 1 echo AVISO: MySQL no responde. Inicia MySQL desde XAMPP para usar la aplicacion.
) else (
    echo AVISO: mysql.exe no esta disponible; los endpoints que usan la base de datos no funcionaran hasta instalar MySQL.
)

echo Iniciando microservicios...
call :launch_api ms-auth 8001
call :launch_api ms-reservas 8002
call :launch_api ms-productos 8003
call :launch_api ms-pedidos 8004

echo Iniciando frontend...
start "Yad Frontend (8080)" /D "%ROOT%frontend\frontend-restaurante" cmd /k "php -S localhost:8080 -t ."

if "%CURL_AVAILABLE%"=="1" (
    echo Verificando endpoints de salud...
    call :check_health ms-auth 8001
    if errorlevel 1 goto :failed
    call :check_health ms-reservas 8002
    if errorlevel 1 goto :failed
    call :check_health ms-productos 8003
    if errorlevel 1 goto :failed
    call :check_health ms-pedidos 8004
    if errorlevel 1 goto :failed
) else (
    echo AVISO: curl.exe no esta disponible; no se pudieron verificar los health checks.
)

echo.
echo Aplicacion iniciada: http://localhost:8080
echo Auth:      http://localhost:8001/health
echo Reservas:  http://localhost:8002/health
echo Productos: http://localhost:8003/health
echo Pedidos:   http://localhost:8004/health
start "" "http://localhost:8080"
exit /b 0

:prepare_service
set "SERVICE=%~1"
set "SERVICE_DIR=%ROOT%backend\%SERVICE%"
if not exist "%SERVICE_DIR%\composer.json" (
    echo ERROR: No se encuentra %SERVICE_DIR%\composer.json
    exit /b 1
)
if not exist "%SERVICE_DIR%\.env" (
    if not exist "%SERVICE_DIR%\.env.example" (
        echo ERROR: No se encuentra %SERVICE_DIR%\.env.example
        exit /b 1
    )
    copy "%SERVICE_DIR%\.env.example" "%SERVICE_DIR%\.env" >nul
    if errorlevel 1 (
        echo ERROR: No se pudo crear %SERVICE_DIR%\.env
        exit /b 1
    )
)
if not exist "%SERVICE_DIR%\vendor\autoload.php" (
    echo Instalando Composer para %SERVICE%...
    pushd "%SERVICE_DIR%"
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
    if errorlevel 1 (
        popd
        echo ERROR: Composer fallo en %SERVICE%
        exit /b 1
    )
    popd
)
if not exist "%SERVICE_DIR%\vendor\autoload.php" (
    echo ERROR: Falta %SERVICE_DIR%\vendor\autoload.php
    exit /b 1
)
exit /b 0

:find_mysql
set "MYSQL_CMD=mysql.exe"
where mysql.exe >nul 2>&1
if not errorlevel 1 exit /b 0
if defined XAMPP_HOME set "MYSQL_CMD=%XAMPP_HOME%\mysql\bin\mysql.exe"
if exist "%MYSQL_CMD%" exit /b 0
exit /b 1

:launch_api
set "SERVICE=%~1"
set "PORT=%~2"
if "%CURL_AVAILABLE%"=="1" (
    curl.exe --fail --silent --max-time 2 "http://localhost:%PORT%/health" >nul 2>&1
    if not errorlevel 1 (
        echo %SERVICE% ya responde en el puerto %PORT%.
        exit /b 0
    )
)
start "Yad %SERVICE% (%PORT%)" /D "%ROOT%backend\%SERVICE%" cmd /k "php -S localhost:%PORT% -t public public/index.php"
exit /b 0

:check_health
set "SERVICE=%~1"
set "PORT=%~2"
for /l %%I in (1,1,20) do (
    curl.exe --fail --silent --max-time 2 "http://localhost:%PORT%/health" >nul 2>&1
    if not errorlevel 1 (
        echo %SERVICE% responde en %PORT%.
        exit /b 0
    )
    timeout /t 1 /nobreak >nul
)
echo ERROR: %SERVICE% no respondio en http://localhost:%PORT%/health
exit /b 1

:php_missing
echo ERROR: PHP no esta en PATH ni en XAMPP_HOME.
echo Agrega PHP 8 o posterior al PATH o define XAMPP_HOME.
goto :failed

:composer_missing
echo ERROR: Composer no esta instalado o no esta en PATH.
echo Instala Composer y vuelve a ejecutar este archivo.
goto :failed

:failed
echo.
echo No se pudo iniciar completamente el proyecto.
pause
exit /b 1
