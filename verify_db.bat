@echo off
setlocal

if not defined XAMPP_HOME (
    for %%D in (C D E) do if not defined XAMPP_HOME if exist "%%D:\xampp\mysql\bin\mysql.exe" set "XAMPP_HOME=%%D:\xampp"
)

set "MYSQL_CMD=mysql.exe"
where mysql.exe >nul 2>&1
if errorlevel 1 (
    if defined XAMPP_HOME (
        if exist "%XAMPP_HOME%\mysql\bin\mysql.exe" (
            set "MYSQL_CMD=%XAMPP_HOME%\mysql\bin\mysql.exe"
        ) else (
            echo ERROR: No se encontro mysql.exe en "%XAMPP_HOME%".
            exit /b 1
        )
    ) else (
        echo ERROR: No se encontro mysql.exe en PATH ni en XAMPP.
        exit /b 1
    )
)

echo === Bases de datos creadas ===
"%MYSQL_CMD%" -u root -e "SHOW DATABASES LIKE 'ms_%';"
if errorlevel 1 exit /b 1

echo.
echo === Tablas ms_auth_db ===
"%MYSQL_CMD%" -u root -e "USE ms_auth_db; SHOW TABLES;"
if errorlevel 1 exit /b 1

echo.
echo === Tablas ms_reservas_db ===
"%MYSQL_CMD%" -u root -e "USE ms_reservas_db; SHOW TABLES;"
if errorlevel 1 exit /b 1

echo.
echo === Tablas ms_productos_db ===
"%MYSQL_CMD%" -u root -e "USE ms_productos_db; SHOW TABLES;"
if errorlevel 1 exit /b 1

echo.
echo === Tablas ms_pedidos_db ===
"%MYSQL_CMD%" -u root -e "USE ms_pedidos_db; SHOW TABLES;"
if errorlevel 1 exit /b 1

pause
exit /b 0
