@echo off
chcp 65001 >nul
title Verificando Servicios
color 0A

echo ============================================================
echo   VERIFICANDO SERVICIOS
echo ============================================================
echo.

echo Verificando health checks...
echo.

echo [1/4] ms-auth (8001)...
curl -s -o nul -w "%{http_code}" http://localhost:8001/health && echo ✓ ms-auth (8001) OK || echo ❌ ms-auth (8001) NO RESPONDE

curl -s -o nul -w "%{http_code}" http://localhost:8002/health && echo ✓ ms-reservas (8002) OK || echo ❌ ms-reservas (8002) NO RESPONDE

curl -s -o nul -w "%{http_code}" http://localhost:8003/health && echo ✓ ms-productos (8003) OK || echo ❌ ms-productos (8003) NO RESPONDE

curl -s -o nul -w "%{http_code}" http://localhost:8004/health && echo ✓ ms-pedidos (8004) OK || echo ❌ ms-pedidos (8004) NO RESPONDE

echo.
echo Verificando CORS...
curl -s -H "Origin: http://localhost:8080" -H "Access-Control-Request-Method: GET" -X OPTIONS http://localhost:8001/health >nul 2>&1 && echo ✓ CORS OK en ms-auth || echo ❌ CORS FALLA en ms-auth

echo.
echo ============================================================
echo   VERIFICACION COMPLETA
echo ============================================================
pause