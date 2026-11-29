@echo off
echo ============================================
echo Instalando dependencias Composer (4 microservicios)
echo ============================================
echo.

cd /d "%~dp0backend\ms-auth"
echo [1/4] Instalando ms-auth...
composer install --no-interaction --prefer-dist --optimize-autoloader
if errorlevel 1 (echo ERROR en ms-auth && pause && exit /b 1)

cd /d "%~dp0backend\ms-reservas"
echo [2/4] Instalando ms-reservas...
composer install --no-interaction --prefer-dist --optimize-autoloader
if errorlevel 1 (echo ERROR en ms-reservas && pause && exit /b 1)

cd /d "%~dp0backend\ms-productos"
echo [3/4] Instalando ms-productos...
composer install --no-interaction --prefer-dist --optimize-autoloader
if errorlevel 1 (echo ERROR en ms-productos && pause && exit /b 1)

cd /d "%~dp0backend\ms-pedidos"
echo [4/4] Instalando ms-pedidos...
composer install --no-interaction --prefer-dist --optimize-autoloader
if errorlevel 1 (echo ERROR en ms-pedidos && pause && exit /b 1)

echo.
echo ============================================
echo ¡Todas las dependencias instaladas correctamente!
echo ============================================
echo.
echo Pasos siguientes:
echo 1. Iniciar MySQL en XAMPP
echo 2. Ejecutar: run_sql.bat
echo 3. Copiar .env.example a .env en cada microservicio
echo 4. Configurar credenciales BD en .env si es necesario
echo.
pause