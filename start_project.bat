@echo off
chcp 65001 >nul
title Yad Restaurante - Iniciador del Proyecto
color 0A

echo ============================================================
echo   YAD RESTAURANTE - INICIADOR AUTOMATICO DEL PROYECTO
echo   Inicia todos los microservicios + Frontend automaticamente
echo ============================================================
echo.

:: ============================================================
% VERIFICAR REQUISITOS
:: ============================================================
echo [1/6] Verificando prerequisitos...

where php >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ ERROR: PHP no encontrado en PATH
    echo    Instala PHP 8.1+ y agregalo al PATH del sistema
    pause
    exit /b 1
)

where mysql >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠ ADVERTENCIA: mysql.exe no en PATH
    echo    Intentando usar XAMPP por defecto...
    set MYSQL_CMD="C:\xampp\mysql\bin\mysql.exe"
) else (
    set MYSQL_CMD=mysql
)

where php >nul 2>&1
echo ✓ PHP encontrado: 
php -v | findstr /R "PHP 8\."

echo ✓ Prerequisitos OK
echo.

:: ============================================================
% VERIFICAR/INICIAR MYSQL (XAMPP)
:: ============================================================
echo [2/6] Verificando MySQL (XAMPP)...

%MYSQL_CMD% -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo.
    echo ❌ MySQL no responde. Intentando iniciar XAMPP MySQL...
    
    :: Intentar iniciar MySQL via XAMPP
    if exist "C:\xampp\mysql\bin\mysqld.exe" (
        echo Iniciando MySQL via XAMPP...
        start "" "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone
        timeout /t 5 >nul
    ) else if exist "C:\xampp\xampp-control.exe" (
        echo Intentando via XAMPP Control Panel...
        start "" "C:\xampp\xampp-control.exe"
        timeout /t 3 >nul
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
    echo ❌ No se pudo iniciar MySQL automaticamente
    echo    Por favor inicia MySQL manualmente en XAMPP Control Panel
    pause
    exit /b 1
)

:mysql_ok
echo ✓ MySQL corriendo
echo.

:: ============================================================
% CREAR BASES DE DATOS
:: ============================================================
echo [3/6] Creando/Verificando bases de datos...

%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
%MYSQL_CMD% -u root -e "CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

if errorlevel 1 (
    echo ❌ Error creando bases de datos
    pause
    exit /b 1
)
echo ✓ Bases de datos creadas/verificadas
echo.

:: ============================================================
% EJECUTAR SCRIPT SQL (TABLAS + DATOS)
:: ============================================================
echo [4/6] Ejecutando script SQL (tablas + datos de prueba)...

if not exist "database_setup.sql" (
    echo ❌ No se encuentra database_setup.sql
    pause
    exit /b 1
)

%MYSQL_CMD% -u root < database_setup.sql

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
echo [5/6] Instalando dependencias Composer (4 microservicios)...

cd /d "%~dp0backend\ms-auth"
echo [1/4] Instalando ms-auth...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
if errorlevel 1 (echo ❌ Error en ms-auth && pause && exit /b 1)
echo ✓ ms-auth

cd /d "%~dp0backend\ms-reservas"
echo [2/4] Instalando ms-reservas...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
if errorlevel 1 (echo ❌ Error en ms-reservas && pause && exit /b 1)
echo ✓ ms-reservas

cd /d "%~dp0backend\ms-productos"
echo [3/4] Instalando ms-productos...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
if errorlevel 1 (echo ❌ Error en ms-productos && pause && exit /b 1)
echo ✓ ms-productos

cd /d "%~dp0backend\ms-pedidos"
echo [4/4] Instalando ms-pedidos...
composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev >nul
if errorlevel 1 (echo ❌ Error en ms-pedidos && pause && exit /b 1)
echo ✓ ms-pedidos

cd /d "%~dp0"
echo.
echo ✓ Todas las dependencias instaladas
echo.

:: ============================================================
% CREAR ARCHIVOS .ENV
:: ============================================================
echo [6/6] Configurando archivos .env...

for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    if not exist "backend\%%s\.env" (
        if exist "backend\%%s\.env.example" (
            copy "backend\%%s\.env.example" "backend\%%s\.env" >nul
            echo ✓ backend\%%s\.env creado
        )
    ) else (
        echo ⚠ backend\%%s\.env ya existe
    )
)

echo.
echo ============================================================
echo   ✅ PROYECTO INICIADO CORRECTAMENTE
echo ============================================================
echo.
echo PROXIMOS PASOS:
echo.
echo 1. CONFIGURAR APACHE (si usas Apache/XAMPP):
echo    - Abre: C:\xampp\apache\conf\httpd.conf
echo    - Descomenta: LoadModule rewrite_module modules/mod_rewrite.so
echo    - Cambia: AllowOverride None  ->  AllowOverride All
echo    - Reinicia Apache en XAMPP Control Panel
echo.
echo 2. INICIAR MICROSERVICIOS (4 terminales separadas):
echo.
echo    Terminal 1 - Auth (puerto 8001):
echo      cd backend\ms-auth\public && php -S localhost:8001
echo.
echo    Terminal 2 - Reservas (puerto 8002):
echo      cd backend\ms-reservas\public && php -S localhost:8002
echo.
echo    Terminal 3 - Productos (puerto 8003):
echo      cd backend\ms-productos\public && php -S localhost:8003
echo.
echo    Terminal 4 - Pedidos (puerto 8004):
echo      cd backend\ms-pedidos\public && php -S localhost:8004
echo.
echo 3. FRONTEND (opcional - puerto 8080):
echo      cd frontend\frontend-restaurante && php -S localhost:8080
echo.
echo 4. EDITAR js/api.js Y CAMBIAR A PUERTOS:
echo    const API_BASE = {
echo        auth: 'http://localhost:8001',
echo:     reservas: 'http://localhost:8002',
echo:     productos: 'http://localhost:8003',
echo:     pedidos: 'http://localhost:8004'
echo: };
echo.
echo 5. ACCEDER A LA APP:
echo    Frontend: http://localhost:8080/index.html
echo    Dashboard: http://localhost:8080/dashboard.html
echo.
echo CREDENCIALES DEMO:
echo   Admin: admin / admin123
echo   Empleado: empleado / empleado123
echo.
echo ============================================================
echo   HEALTH CHECKS (verificar que todo funciona):
echo   curl http://localhost:8001/health
echo   curl http://localhost:8002/health
echo   curl http://localhost:8003/health
echo   curl http://localhost:8004/health
echo ============================================================
echo.
pause