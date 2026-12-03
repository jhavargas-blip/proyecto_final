@echo off
setlocal
cd /d "%~dp0"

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
            echo ERROR: No se encontro "%XAMPP_HOME%\mysql\bin\mysql.exe".
            exit /b 1
        )
    ) else (
        echo ERROR: No se encontro mysql.exe en PATH ni en XAMPP.
        exit /b 1
    )
)
if not exist "database_setup.sql" (
    echo ERROR: No se encontro database_setup.sql.
    exit /b 1
)

"%MYSQL_CMD%" -u root < "database_setup.sql"
if errorlevel 1 (
    echo ERROR: No se pudo ejecutar database_setup.sql.
    exit /b 1
)

echo Base de datos creada correctamente.
pause
exit /b 0
