<#>
.SYNOPSIS
    Yad Restaurante - Instalador Automatizado Completo
.DESCRIPTION
    Instala dependencias, crea BD, ejecuta SQL, configura .env y inicia microservicios
.NOTES
    Autor: leonardo
    Proyecto: Yad Restaurante - Sistema Web de Reservas y Pedidos
#>

param(
    [switch]$SkipComposer,
    [switch]$SkipDatabase,
    [switch]$SkipServers,
    [string]$PhpPath = "php",
    [string]$MysqlPath = "mysql",
    [string]$XamppPath = "C:\xampp"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Colores para output
$Green  = [ConsoleColor]::Green
$Yellow = [ConsoleColor]::Yellow
$Red    = [ConsoleColor]::Red
$Cyan   = [ConsoleColor]Cyan
$Gray   = [ConsoleColor]Gray

function Write-Header($msg) {
    Write-Host "`n============================================================" -Fore $Cyan
    Write-Host "  $msg" -Fore $Cyan
    Write-Host "============================================================" -Fore $Cyan
}

function Write-Step($num, $total, $msg) {
    Write-Host "`n[$num/6] $msg" -Fore $Yellow
}

function Write-Success($msg) { Write-Host "  ✓ $msg" -Fore $Green }
function Write-Warning($msg) { Write-Host "  ⚠ $msg" -Fore $Yellow }
function Write-ErrorMsg($msg) { Write-Host "  ❌ $msg" -Fore $Red }
function Write-Info($msg) { Write-Host "  $msg" -Fore $Gray }

function Test-Command($cmd, $name) {
    try {
        $null = & $cmd --version 2>$null
        return $true
    } catch {
        Write-ErrorMsg "$name no encontrado en PATH"
        return $false
    }
}

function Test-MySQL {
    param($mysqlCmd)
    try {
        & $mysqlCmd -u root -e "SELECT 1;" | Out-Null
        return $true
    } catch {
        return $false
    }
}

# ============================================================
# INICIO
# ============================================================
Clear-Host
Write-Host "============================================================" -Fore Cyan
Write-Host "  YAD RESTAURANTE - INSTALADOR AUTOMATICO COMPLETO" -Fore Cyan
Write-Host "  Instala dependencias + Base de Datos + SQL + Servidores" -Fore Cyan
Write-Host "============================================================" -Fore Cyan

$BaseDir = $PSScriptRoot
$Services = @("ms-auth", "ms-reservas", "ms-productos", "ms-pedidos")
$Ports = @{ "ms-auth"=8001; "ms-reservas"=8002; "ms-productos"=8003; "ms-pedidos"=8004 }

# ============================================================
# 1. VERIFICAR REQUISITOS
# ============================================================
Write-Step 1 6 "Verificando prerequisitos..."

if (-not (Test-Command php "PHP")) { Write-ErrorMsg "PHP no encontrado"; exit 1 }
$phpVersion = php -r "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION;"
if ([version]$phpVersion -lt [version]"8.1") { Write-Warning "PHP $phpVersion detectado. Se recomienda 8.1+" }

if (-not (Test-Command composer "Composer")) { Write-ErrorMsg "Composer no encontrado"; exit 1 }
if (-not (Test-Command $MysqlPath "MySQL")) { Write-Warning "MySQL no en PATH. Usando XAMPP..."; $MysqlCmd = "$XamppPath\mysql\bin\mysql.exe" } else { $MysqlCmd = $MysqlPath }

Write-Success "Prerequisitos OK"

# ============================================================
# 2. INSTALAR DEPENDENCIAS COMPOSER
# ============================================================
if (-not $SkipComposer) {
    Write-Step 2 6 "Instalando dependencias Composer (4 microservicios)"
    
    foreach ($svc in $Services) {
        $i = $Services.IndexOf($svc) + 1
        Write-Host "  [$i/4] Instalando $svc..." -NoNewline
        Push-Location "$PSScriptRoot\backend\$svc"
        try {
            composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev 2>&1 | Out-Null
            Write-Success "$svc listo"
        } catch {
            Write-ErrorMsg "Error en $svc"; exit 1
        } finally { Pop-Location }
    }
} else { Write-Warning "Saltando Composer (--SkipComposer)" }

# ============================================================
# 3. CREAR ARCHIVOS .ENV
# ============================================================
Write-Step 3 6 "Configurando archivos .env"

foreach ($svc in $Services) {
    $envFile = "backend\$svc\.env"
    $example = "backend\$svc\.env.example"
    if (-not (Test-Path $envFile) -and (Test-Path $example)) {
        Copy-Item $example $envFile
        Write-Success "$svc/.env creado"
    } elseif (Test-Path $envFile) {
        Write-Warning "$svc/.env ya existe (se omite)"
    }
}

# ============================================================
# 4. BASE DE DATOS
# ============================================================
if (-not $SkipDatabase) {
    Write-Step 4 6 "Configurando Base de Datos (MySQL)"
    
    # Verificar MySQL
    $mysqlCmd = if (Test-Path "$XamppPath\mysql\bin\mysql.exe") { "$XamppPath\mysql\bin\mysql.exe" } else { "mysql" }
    
    if (-not (Test-MySQL $mysqlCmd)) {
        Write-Warning "MySQL no responde. Intentando iniciar via XAMPP..."
        if (Test-Path "$XamppPath\mysql\bin\mysqld.exe") {
            Start-Process "$XamppPath\mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=`"$XamppPath\mysql\bin\my.ini`"", "--standalone" -WindowStyle Hidden
            Start-Sleep 5
        } elseif (Test-Path "$XamppPath\xampp-control.exe") {
            Start-Process "$XamppPath\xampp-control.exe"
            Start-Sleep 3
        }
        # Reintentar conexión
        for ($i=0; $i -lt 30; $i++) {
            if (Test-MySQL $mysqlCmd) { break }
            Start-Sleep 1
        }
        if (-not (Test-MySQL $mysqlCmd)) { Write-ErrorMsg "No se pudo conectar a MySQL"; exit 1 }
    }
    
    Write-Success "Conexión MySQL OK"
    
    # Crear bases de datos
    $dbs = @("ms_auth_db", "ms_reservas_db", "ms_productos_db", "ms_pedidos_db")
    foreach ($db in $dbs) {
        & $mysqlCmd -u root -e "CREATE DATABASE IF NOT EXISTS $db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>$null
    }
    Write-Success "Bases de datos creadas"
    
    # Ejecutar SQL
    $sqlFile = "$PSScriptRoot\database_setup.sql"
    if (Test-Path $sqlFile) {
        & $MysqlCmd -u root < $sqlFile
        if ($LASTEXITCODE -ne 0) { Write-ErrorMsg "Error en SQL"; exit 1 }
        Write-Success "Tablas y datos de prueba creados"
    }
}

# ============================================================
# 5. INICIAR MICROSERVICIOS
# ============================================================
if (-not $SkipServers) {
    Write-Step 5 6 "Iniciando microservicios (4 terminales)"
    
    Write-Warning "Se abrirán 4 ventanas de terminal separadas para los microservicios"
    Write-Warning "Mantén las ventanas abiertas mientras uses la aplicación"
    
    $services = @(
        @{ Name="ms-auth"; Port=8001; Path="backend\ms-auth\public" },
        @{ Name="ms-reservas"; Port=8002; Path="backend\ms-reservas\public" },
        @{ Name="ms-productos"; Port=8003; Path="backend\ms-productos\public" },
        @{ Name="ms-pedidos"; Port=8004; Path="backend\ms-pedidos\public" }
    )
    
    foreach ($svc in $services) {
        $title = "YAD - $($svc.Name) - Puerto $($svc.Port)"
        $cmd = "cd `"$PSScriptRoot\$($svc.Path)`" && php -S localhost:$($svc.Port)"
        Start-Process powershell -ArgumentList "-NoExit", "-Command", "`$Host.UI.RawUI.WindowTitle = '$title'; $cmd" -WindowStyle Normal
        Write-Success "Iniciado $($svc.Name) en puerto $($svc.Port)"
        Start-Sleep 1
    }
    
    Write-Step 6 6 "Iniciando Frontend (puerto 8080)"
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd `'$PSScriptRoot\frontend\frontend-restaurante`"; php -S localhost:8080" -WindowStyle Normal
    Write-Success "Frontend iniciado en http://localhost:8080"
}

# ============================================================
# RESUMEN FINAL
# ============================================================
Write-Header "RESUMEN FINAL"

Write-Host "`n📋 SERVICIOS ACTIVOS:" -Fore $Cyan
$services = @(
    @{ Name="Auth"; Port=8001; Health="http://localhost:8001/health" },
    @{ Name="Reservas"; Port=8002; Health="http://localhost:8002/health" },
    @{ Name="Productos"; Port=8003; Health="http://localhost:8003/health" },
    @{ Name="Pedidos"; Port=8004; Health="http://localhost:8004/health" },
    @{ Name="Frontend"; Port=8080; Health="http://localhost:8080/index.html" }
)

$services | ForEach-Object {
    Write-Host "  [$($_.Port)] $($_.Name): $($_.Health)" -Fore $Gray
}

Write-Host "`n🌐 ACCESO:" -Fore $Cyan
Write-Host "  Frontend:  http://localhost:8080/index.html" -Fore $Gray
Write-Host "  Dashboard: http://localhost:8080/dashboard.html" -Fore $Gray

Write-Host "`n🔐 CREDENCIALES DEMO:" -Fore $Cyan
Write-Host "  Admin:      admin / admin123" -Fore $Gray
Write-Host "  Empleado:   empleado / empleado123" -Fore $Gray

Write-Host "`n🔍 HEALTH CHECKS:" -Fore $Cyan
Write-Host "  curl http://localhost:8001/health" -Fore $Gray
Write-Host "  curl http://localhost:8002/health" -Fore $Gray
Write-Host "  curl http://localhost:8003/health" -Fore $Gray
Write-Host "  curl http://localhost:8004/health" -Fore $Gray

Write-Host "`n============================================================" -Fore $Cyan
Write-Host "  🎉 ¡PROYECTO LISTO PARA USAR!" -Fore $Green
Write-Host "============================================================" -Fore $Cyan

# Mantener ventana abierta
Write-Host "`nPresiona Enter para cerrar..." -Fore $Gray
Read-Host | Out-Null