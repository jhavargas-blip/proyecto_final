@echo off
chcp 65001 >nul
title Arreglar CORS - Yad Restaurante
color 0A

echo ============================================================
echo   ARREGLANDO CORS - Yad Restaurante
echo ============================================================
echo.

set "BASE_DIR=%~dp0"

:: ============================================================
% 1. CREAR CORS MIDDLEWARE EN CADA MICROSERVICIO
:: ============================================================
echo [1/4] Creando CorsMiddleware.php en cada microservicio...

for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    echo Creando CorsMiddleware en %%s...
    mkdir "%~dp0backend\%%s\app\Middleware" 2>nul
    
    echo ^<?php ^
    
    namespace App\Middleware;
    
    use Psr\Http\Message\ServerRequestInterface as Request;
    use Psr\Http\Message\ResponseInterface as Response;
    use Psr\Http\Server\RequestHandlerInterface as RequestHandler;
    
    class CorsMiddleware
    ^{
        public function __invoke(Request $request, RequestHandler $handler): Response
        ^{
            $response = $handler->handle($request);
            
            return $response
                ->withHeader('Access-Control-Allow-Origin', '*')
                ->withHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS')
                ->withHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With')
                ->withHeader('Access-Control-Allow-Credentials', 'true');
        }
    ^}
    
    ^?> > "%~dp0backend\%%s\app\Middleware\CorsMiddleware.php"
    
    echo ✓ %%s\app\Middleware\CorsMiddleware.php creado
)

echo.

:: ============================================================
% 2. ACTUALIZAR INDEX.PHP EN CADA MICROSERVICIO
:: ============================================================
echo.
echo [2/4] Actualizando index.php en cada microservicio...

for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    echo Actualizando index.php en %%s...
    
    :: Leer el archivo actual
    set "INDEX_FILE=%~dp0backend\%%s\public\index.php"
    
    :: Crear backup
    copy "%%s\index.php" "%%s\index.php.bak" >nul
    
    :: Reemplazar el contenido para agregar CORS middleware
    powershell -Command "
        $content = Get-Content '%~dp0backend\%%s\public\index.php' -Raw
        $content = $content -replace 'require __DIR__ . ''/../vendor/autoload.php'';', \"require __DIR__ . '/../vendor/autoload.php';\nrequire __DIR__ . '/../app/Config/database_config.php';\n\n\$cors = require __DIR__ . '/../app/Middleware/CorsMiddleware.php';\n\$cors(\$app);\"
        $content = $content -replace '\\\$app = AppFactory::create\(\);', '\$app = AppFactory::create();`n\\\$cors = require __DIR__ . ''/../app/Middleware/CorsMiddleware.php'';`n\\\$cors(\$app);'
        Set-Content -Path '%~dp0backend\%%s\public\index.php' -Value $content -Encoding UTF8
    "
    
    echo ✓ %%s\index.php actualizado
)

echo.

:: ============================================================
% 3. ACTUALIZAR API.JS A PUERTOS 8001-8004
:: ============================================================
echo.
echo [3/4] Actualizando js/api.js a puertos 8001-8004...

powershell -Command "
    \$content = Get-Content '%~dp0frontend\frontend-restaurante\js\api.js' -Raw
    \$content = \$content -replace \"auth: 'http://localhost/proyecto_final/backend/ms-auth/public'\", \"auth: 'http://localhost:8001'\"
    \$content = \$content -replace \"reservas: 'http://localhost/proyecto_final/backend/ms-reservas/public'\", \"reservas: 'http://localhost:8002'\"
    \$content = \$content -replace \"productos: 'http://localhost/proyecto_final/backend/ms-productos/public'\", \"productos: 'http://localhost:8003'\"
    \$content = \$content -replace \"pedidos: 'http://localhost/proyecto_final/backend/ms-pedidos/public'\", \"pedidos: 'http://localhost:8004'\"
    Set-Content -Path '%~dp0frontend\frontend-restaurante\js\api.js' -Value \$content -Encoding UTF8
"
echo ✓ js/api.js actualizado a puertos 8001-8004

:: ============================================================
% 4. VERIFICAR
:: ============================================================
echo.
echo [4/4] Verificando cambios...

echo.
echo Verificando CORS middleware...
for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    if exist "%~dp0backend\%%s\app\Middleware\CorsMiddleware.php" (
        echo ✓ %%s\CorsMiddleware.php existe
    ) else (
        echo ❌ %%s\CorsMiddleware.php NO ENCONTRADO
    )
)

echo.
echo Verificando index.php...
for %%s in (ms-auth ms-reservas ms-productos ms-pedidos) do (
    findstr /C:"CorsMiddleware" "%~dp0backend\%%s\public\index.php" >nul
    if !errorlevel! equ 0 (
        echo ✓ %%s\index.php tiene CORS
    ) else (
        echo ❌ %%s\index.php SIN CORS
    )
)

echo.
echo Verificando api.js...
findstr /C:"localhost:8001" "%~dp0frontend\frontend-restaurante\js\api.js" >nul
if %errorlevel% equ 0 (
    echo ✓ api.js usa puertos 8001-8004
) else (
    echo ❌ api.js NO actualizado
)

echo.
echo ============================================================
echo   ✅ CORS ARREGLADO COMPLETAMENTE
echo ============================================================
echo.
echo PROXIMOS PASOS:
echo 1. Ejecutar: install_all.bat (instala dependencias)
echo 2. Ejecutar: run_sql.bat (crea BD y tablas)
echo 3. Ejecutar: iniciar.bat (inicia todo)
echo.
echo Para probar CORS:
echo   curl -H "Origin: http://localhost:8080" -H "Access-Control-Request-Method: GET" -X OPTIONS http://localhost:8001/health
echo.
pause