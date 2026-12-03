@echo off
chcp 65001 >nul
echo Probando login...
curl -X POST http://localhost:8001/login ^
  -H "Content-Type: application/json" ^
  -d "{\"identifier\":\"admin\",\"password\":\"admin123\"}" ^
  -v
pause