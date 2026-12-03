@echo off
chcp 65001 >nul
echo Verificando servicios...
echo.

echo [1/4] Verificando ms-auth (8001)...
curl -s http://localhost:8001/health >nul 2>&1 && echo ✓ ms-auth (8001) OK || echo ❌ ms-auth (8001) NO RESPONDE

echo [2/4] Verificando ms-reservas (8002)...
curl -s http://localhost:8002/health >nul 2>&1 && echo ✓ ms-reservas (8002) OK || echo ❌ ms-reservas (8002) NO RESPONDE

echo [3/4] Verificando ms-productos (8003)...
curl -s http://localhost:8003/health >nul 2>&1 && echo ✓ ms-productos (8003) OK || echo ❌ ms-productos (8003) NO RESPONDE

echo [4/4] Verificando ms-pedidos (8004)...
curl -s http://localhost:8004/health >nul 2>&1 && echo ✓ ms-pedidos (8004) OK || echo ❌ ms-pedidos (8004) NO RESPONDE

echo.
echo Verificando CORS...
curl -s -H "Origin: http://localhost:8080" -H "Access-Control-Request-Method: GET" -X OPTIONS http://localhost:8001/health >nul 2>&1 && echo ✓ CORS OK en ms-auth || echo ❌ CORS FALLA en ms-auth

echo.
echo ============================================================
echo   VERIFICACION COMPLETA
echo ============================================================
pause