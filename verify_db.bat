@echo off
echo === Bases de datos creadas ===
"C:\xampp\mysql\bin\mysql.exe" -u root -e "SHOW DATABASES LIKE 'ms_%';"
echo.
echo === Tablas ms_auth_db ===
"C:\xampp\mysql\bin\mysql.exe" -u root -e "USE ms_auth_db; SHOW TABLES; SELECT * FROM usuarios;"
echo.
echo === Tablas ms_reservas_db ===
"C:\xampp\mysql\bin\mysql.exe" -u root -e "USE ms_reservas_db; SHOW TABLES; SELECT * FROM mesas; SELECT * FROM reservas;"
echo.
echo === Tablas ms_productos_db ===
"C:\xampp\mysql\bin\mysql.exe" -u root -e "USE ms_productos_db; SHOW TABLES; SELECT * FROM categorias; SELECT * FROM productos;"
echo.
echo === Tablas ms_pedidos_db ===
"C:\xampp\mysql\bin\mysql.exe" -u root -e "USE ms_pedidos_db; SHOW TABLES; SELECT * FROM pedidos; SELECT * FROM detalles_pedidos;"
pause