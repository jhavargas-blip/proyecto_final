@echo off
"C:\xampp\mysql\bin\mysql.exe" -u root < "C:\xampp\htdocs\proyecto_final\database_setup.sql"
echo.
echo Base de datos creada correctamente.
pause