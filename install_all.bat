@echo off
chcp 65001 >nul
title Instalador Yad - Instalacion Completa
echo ============================================================
echo   INSTALADOR COMPLETO - RESTAURANTE XYZ
echo   Instala dependencias + Base de Datos + Configuracion
echo ============================================================
echo.

set "BASE_DIR=%~dp0"
if not defined XAMPP_HOME (
    for %%D in (C D E) do if not defined XAMPP_HOME if exist "%%D:\xampp\php\php.exe" set "XAMPP_HOME=%%D:\xampp"
)
if defined XAMPP_HOME set "PATH=%XAMPP_HOME%\php;%PATH%"

:: ============================================================
:: VERIFICAR REQUISITOS
:: ============================================================
echo [1/6] Verificando prerequisitos...

where php >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ ERROR: PHP no encontrado en PATH
    echo    Instala PHP 8.0+ o agrega la carpeta php de XAMPP al PATH
    pause
    exit /b 1
)

where composer >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ ERROR: Composer no encontrado en PATH
    echo    Instala Composer: https://getcomposer.org/download/
    pause
    exit /b 1
)

set "MYSQL_CMD=mysql.exe"
where mysql.exe >nul 2>&1
if errorlevel 1 (
    if not defined XAMPP_HOME (
        echo ❌ ERROR: mysql.exe no encontrado en PATH ni en XAMPP
        pause
        exit /b 1
    )
    if not exist "%XAMPP_HOME%\mysql\bin\mysql.exe" (
        echo ❌ ERROR: No se encuentra "%XAMPP_HOME%\mysql\bin\mysql.exe"
        pause
        exit /b 1
    )
    set "MYSQL_CMD=%XAMPP_HOME%\mysql\bin\mysql.exe"
)

echo ✓ Prerequisitos OK
echo.

:: ============================================================
:: INSTALAR DEPENDENCIAS COMPOSER
:: ============================================================
echo [2/6] Instalando dependencias Composer (4 microservicios)...
echo.

cd /d "%BASE_DIR%backend\ms-auth"
echo [2.1/4] Instalando ms-auth...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
if errorlevel 1 (echo ❌ ERROR en ms-auth && pause && exit /b 1)
echo ✓ ms-auth listo

cd /d "%BASE_DIR%backend\ms-reservas"
echo [2.2/4] Instalando ms-reservas...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
if errorlevel 1 (echo ❌ ERROR en ms-reservas && pause && exit /b 1)
echo ✓ ms-reservas listo

cd /d "%BASE_DIR%backend\ms-productos"
echo [2.3/4] Instalando ms-productos...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
if errorlevel 1 (echo ❌ ERROR en ms-productos && pause && exit /b 1)
echo ✓ ms-productos listo

cd /d "%BASE_DIR%backend\ms-pedidos"
echo [2.4/4] Instalando ms-pedidos...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
if errorlevel 1 (echo ❌ ERROR en ms-pedidos && pause && exit /b 1)
echo ✓ ms-pedidos listo

echo.
echo ✓ Todas las dependencias instaladas
echo.

:: ============================================================
:: CREAR ARCHIVOS .ENV DESDE .ENV.EXAMPLE
:: ============================================================
echo [3/6] Configurando archivos .env...
cd /d "%BASE_DIR%"

if not exist "backend\ms-auth\.env" (
    if not exist "backend\ms-auth\.env.example" (echo ❌ ERROR: Falta backend\ms-auth\.env.example && pause && exit /b 1)
    copy "backend\ms-auth\.env.example" "backend\ms-auth\.env" >nul
    if errorlevel 1 (echo ❌ ERROR creando backend\ms-auth\.env && pause && exit /b 1)
    echo ✓ backend\ms-auth\.env creado
) else (
    echo ⚠ backend\ms-auth\.env ya existe (se omite)
)

if not exist "backend\ms-reservas\.env" (
    if not exist "backend\ms-reservas\.env.example" (echo ❌ ERROR: Falta backend\ms-reservas\.env.example && pause && exit /b 1)
    copy "backend\ms-reservas\.env.example" "backend\ms-reservas\.env" >nul
    if errorlevel 1 (echo ❌ ERROR creando backend\ms-reservas\.env && pause && exit /b 1)
    echo ✓ backend\ms-reservas\.env creado
) else (
    echo ⚠ backend\ms-reservas\.env ya existe (se omite)
)

if not exist "backend\ms-productos\.env" (
    if not exist "backend\ms-productos\.env.example" (echo ❌ ERROR: Falta backend\ms-productos\.env.example && pause && exit /b 1)
    copy "backend\ms-productos\.env.example" "backend\ms-productos\.env" >nul
    if errorlevel 1 (echo ❌ ERROR creando backend\ms-productos\.env && pause && exit /b 1)
    echo ✓ backend\ms-productos\.env creado
) else (
    echo ⚠ backend\ms-productos\.env ya existe (se omite)
)

if not exist "backend\ms-pedidos\.env" (
    if not exist "backend\ms-pedidos\.env.example" (echo ❌ ERROR: Falta backend\ms-pedidos\.env.example && pause && exit /b 1)
    copy "backend\ms-pedidos\.env.example" "backend\ms-pedidos\.env" >nul
    if errorlevel 1 (echo ❌ ERROR creando backend\ms-pedidos\.env && pause && exit /b 1)
    echo ✓ backend\ms-pedidos\.env creado
) else (
    echo ⚠ backend\ms-pedidos\.env ya existe (se omite)
)
echo.

:: ============================================================
:: CREAR BASES DE DATOS EN MYSQL (XAMPP)
:: ============================================================
echo [4/6] Creando bases de datos en MySQL (XAMPP)...

echo Verificando conexion MySQL...
"%MYSQL_CMD%" -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo.
    echo ❌ ERROR: No se puede conectar a MySQL
    echo.
    echo Posibles causas:
    echo   - MySQL no esta corriendo en XAMPP Control Panel
    echo   - Puerto 3306 ocupado
    echo   - Password de root diferente (por defecto vacio en XAMPP)
    echo.
    echo Solucion:
    echo   1. Abre XAMPP Control Panel
    echo   2. Click "Start" en MySQL (debe ponerse verde)
    echo   3. Vuelve a ejecutar este instalador
    echo.
    pause
    exit /b 1
)

echo ✓ Conexion MySQL OK
echo Creando bases de datos...

"%MYSQL_CMD%" -u root -e "CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if errorlevel 1 (echo ❌ ERROR creando ms_auth_db && pause && exit /b 1)
"%MYSQL_CMD%" -u root -e "CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if errorlevel 1 (echo ❌ ERROR creando ms_reservas_db && pause && exit /b 1)
"%MYSQL_CMD%" -u root -e "CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if errorlevel 1 (echo ❌ ERROR creando ms_productos_db && pause && exit /b 1)
"%MYSQL_CMD%" -u root -e "CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if errorlevel 1 (echo ❌ ERROR creando ms_pedidos_db && pause && exit /b 1)

if errorlevel 1 (
    echo ❌ ERROR creando bases de datos
    pause
    exit /b 1
)

echo ✓ Bases de datos creadas
echo.

:: ============================================================
:: EJECUTAR SCRIPT SQL COMPLETO (TABLAS + DATOS)
:: ============================================================
echo [5/6] Ejecutando script SQL (tablas + datos de prueba)...

if not exist "%BASE_DIR%database_setup.sql" (
    echo ❌ ERROR: No se encuentra database_setup.sql
    pause
    exit /b 1
)

"%MYSQL_CMD%" -u root < "%BASE_DIR%database_setup.sql"

if errorlevel 1 (
    echo ❌ ERROR ejecutando script SQL
    echo Revisa database_setup.sql o ejecuta manualmente:
    echo   mysql -u root < database_setup.sql
    pause
    exit /b 1
)

echo ✓ Tablas y datos de prueba creados
echo.

:: ============================================================
:: VERIFICAR INSTALACION
:: ============================================================
echo [6/6] Verificando instalacion...

echo Verificando vendor/ en microservicios...
if exist "backend\ms-auth\vendor\autoload.php" (echo ✓ ms-auth\vendor) else (echo ❌ ms-auth\vendor FALTA)
if exist "backend\ms-reservas\vendor\autoload.php" (echo ✓ ms-reservas\vendor) else (echo ❌ ms-reservas\vendor FALTA)
if exist "backend\ms-productos\vendor\autoload.php" (echo ✓ ms-productos\vendor) else (echo ❌ ms-productos\vendor FALTA)
if exist "backend\ms-pedidos\vendor\autoload.php" (echo ✓ ms-pedidos\vendor) else (echo ❌ ms-pedidos\vendor FALTA)

echo.
echo Verificando archivos .env...
if exist "backend\ms-auth\.env" (echo ✓ ms-auth\.env) else (echo ⚠ ms-auth\.env no existe)
if exist "backend\ms-reservas\.env" (echo ✓ ms-reservas\.env) else (echo ⚠ ms-reservas\.env no existe)
if exist "backend\ms-productos\.env" (echo ✓ ms-productos\.env) else (echo ⚠ ms-productos\.env no existe)
if exist "backend\ms-pedidos\.env" (echo ✓ ms-pedidos\.env) else (echo ⚠ ms-pedidos\.env no existe)

echo.
echo Verificando bases de datos...
"%MYSQL_CMD%" -u root -e "SHOW DATABASES LIKE 'ms_%';" 2>nul

echo.
echo ============================================================
echo   ✅ INSTALACION COMPLETADA EXITOSAMENTE
echo ============================================================
echo.
echo PROXIMOS PASOS:
echo.
echo 1. Inicia MySQL desde XAMPP Control Panel.
echo 2. Ejecuta start_all.bat para iniciar los servicios y el frontend.
echo 3. Accede a http://localhost:8080
echo.
echo CREDENCIALES DEMO:
echo    Usuario: admin      | Password: admin123      (Administrador)
echo    Usuario: empleado   | Password: empleado123   (Empleado)
echo.
echo ============================================================
pause
exit /b 0