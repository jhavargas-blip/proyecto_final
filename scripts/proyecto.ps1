param(
    [ValidateSet('Install', 'Start')]
    [string]$Mode = 'Start'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$services = @(
    @{ Name = 'ms-auth'; Port = 8001 },
    @{ Name = 'ms-reservas'; Port = 8002 },
    @{ Name = 'ms-productos'; Port = 8003 },
    @{ Name = 'ms-pedidos'; Port = 8004 }
)

function Get-XamppRoots {
    $roots = @()
    if ($env:XAMPP_HOME) {
        $roots += $env:XAMPP_HOME
    }
    $roots += @('C:\xampp', 'D:\xampp', 'E:\xampp', 'F:\xampp')
    return $roots | Select-Object -Unique
}

function Get-PhpPath {
    $command = Get-Command php -ErrorAction SilentlyContinue
    if ($command -and $command.Source) {
        return $command.Source
    }

    foreach ($xampp in Get-XamppRoots) {
        $candidate = Join-Path $xampp 'php\php.exe'
        if (Test-Path $candidate) {
            return $candidate
        }
    }

    throw 'No se encontro PHP. Instala XAMPP o agrega PHP 8+ al PATH.'
}

function Get-ComposerCommand {
    param([string]$PhpPath)

    $command = Get-Command composer -ErrorAction SilentlyContinue
    if ($command -and $command.Source) {
        return @{ Path = $command.Source; Prefix = @() }
    }

    $candidates = @()
    if ($env:ProgramData) {
        $candidates += Join-Path $env:ProgramData 'ComposerSetup\bin\composer.bat'
        $candidates += Join-Path $env:ProgramData 'ComposerSetup\bin\composer.phar'
    }
    $candidates += 'C:\composer.phar'

    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            if ($candidate.EndsWith('.phar', [StringComparison]::OrdinalIgnoreCase)) {
                return @{ Path = $PhpPath; Prefix = @($candidate) }
            }
            return @{ Path = $candidate; Prefix = @() }
        }
    }

    throw 'No se encontro Composer. Instala Composer 2 y vuelve a ejecutar este archivo.'
}

function Ensure-EnvironmentFiles {
    foreach ($service in $services) {
        $servicePath = Join-Path $root "backend\$($service.Name)"
        $envPath = Join-Path $servicePath '.env'
        $examplePath = Join-Path $servicePath '.env.example'

        if (-not (Test-Path $envPath)) {
            if (-not (Test-Path $examplePath)) {
                throw "Falta el archivo de configuracion $examplePath"
            }
            Copy-Item $examplePath $envPath
            Write-Host "Configuracion creada: backend\$($service.Name)\.env"
        }
    }
}

function Install-ComposerDependencies {
    param([string]$PhpPath)

    $composer = Get-ComposerCommand -PhpPath $PhpPath
    foreach ($service in $services) {
        $servicePath = Join-Path $root "backend\$($service.Name)"
        Write-Host "Instalando dependencias de $($service.Name)..."
        Push-Location $servicePath
        try {
            $arguments = @()
            $arguments += $composer.Prefix
            $arguments += @('install', '--no-interaction', '--prefer-dist', '--optimize-autoloader')
            & $composer.Path @arguments
            if ($LASTEXITCODE -ne 0) {
                throw "Composer fallo al instalar dependencias de $($service.Name)."
            }
        }
        finally {
            Pop-Location
        }
    }
}

function Get-MySqlPath {
    $command = Get-Command mysql -ErrorAction SilentlyContinue
    if ($command -and $command.Source) {
        return $command.Source
    }

    foreach ($xampp in Get-XamppRoots) {
        $candidate = Join-Path $xampp 'mysql\bin\mysql.exe'
        if (Test-Path $candidate) {
            return $candidate
        }
    }

    return $null
}

function Get-EnvironmentValue {
    param(
        [string]$Path,
        [string]$Name,
        [string]$DefaultValue = ''
    )

    foreach ($line in Get-Content $Path) {
        if ($line -match ('^\s*' + [regex]::Escape($Name) + '\s*=\s*(.*?)\s*$')) {
            $value = $Matches[1]
            if ($value.Length -ge 2 -and
                (($value.StartsWith('"') -and $value.EndsWith('"')) -or
                ($value.StartsWith("'") -and $value.EndsWith("'")))) {
                return $value.Substring(1, $value.Length - 2)
            }
            return $value
        }
    }

    return $DefaultValue
}

function Import-DatabaseSetup {
    $mysqlPath = Get-MySqlPath
    if (-not $mysqlPath) {
        Write-Warning 'No se encontro mysql.exe. Inicia MySQL e importa database_setup.sql manualmente si necesitas crear la base de datos.'
        return
    }

    $authEnv = Join-Path $root 'backend\ms-auth\.env'
    $mysqlArgs = @(
        "--host=$(Get-EnvironmentValue $authEnv 'DB_HOST' '127.0.0.1')",
        "--user=$(Get-EnvironmentValue $authEnv 'DB_USER' 'root')"
    )
    $password = Get-EnvironmentValue $authEnv 'DB_PASS'
    if ($password) {
        $mysqlArgs += "--password=$password"
    }

    $connection = & $mysqlPath @mysqlArgs --batch --skip-column-names --execute 'SELECT 1' 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "No se pudo conectar a MySQL: $connection. Inicia MySQL y revisa DB_HOST, DB_USER y DB_PASS en los archivos .env. No se importo la base de datos."
        return
    }

    $schemaQuery = "SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name IN ('ms_auth_db','ms_reservas_db','ms_productos_db','ms_pedidos_db')"
    $schemaCountOutput = & $mysqlPath @mysqlArgs --batch --skip-column-names --execute $schemaQuery 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo consultar el estado de las bases de datos: $schemaCountOutput"
    }

    $schemaCount = [int]($schemaCountOutput | Select-Object -Last 1)
    if ($schemaCount -eq 0) {
        $defaultAnswer = 'S'
        Write-Host 'No existen las bases de datos del proyecto.'
    }
    else {
        $defaultAnswer = 'N'
        Write-Warning "Ya existen $schemaCount de las 4 bases. El SQL puede agregar datos de ejemplo duplicados."
    }

    $answer = Read-Host "Importar database_setup.sql? (S/N, predeterminado $defaultAnswer)"
    if ([string]::IsNullOrWhiteSpace($answer)) {
        $answer = $defaultAnswer
    }
    if ($answer -notmatch '^(s|si|y|yes)$') {
        Write-Host 'Importacion de base de datos omitida.'
        return
    }

    $sqlPath = Join-Path $root 'database_setup.sql'
    $sql = Get-Content $sqlPath -Raw
    $sql | & $mysqlPath @mysqlArgs
    if ($LASTEXITCODE -ne 0) {
        throw 'Fallo la importacion de database_setup.sql. Revisa MySQL y las credenciales de los archivos .env.'
    }

    Write-Host 'Bases de datos, tablas y datos de prueba preparados.'
}

function Test-TcpPort {
    param([int]$Port)

    if (Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue) {
        $listeners = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue)
        if ($listeners.Count -gt 0) {
            return $true
        }
    }

    foreach ($address in @('127.0.0.1', '::1')) {
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $result = $client.BeginConnect($address, $Port, $null, $null)
            if ($result.AsyncWaitHandle.WaitOne(500)) {
                $client.EndConnect($result)
                return $true
            }
        }
        catch {
        }
        finally {
            $client.Close()
        }
    }

    return $false
}

function Test-ServiceHealth {
    param(
        [string]$Name,
        [int]$Port
    )

    try {
        $health = Invoke-RestMethod -Uri "http://localhost:$Port/health" -TimeoutSec 2
        return $health.status -eq 'ok' -and $health.service -eq $Name
    }
    catch {
        return $false
    }
}

function Start-PhpServer {
    param(
        [string]$PhpPath,
        [string]$WorkingDirectory,
        [int]$Port,
        [string]$DocumentRoot
    )

    $arguments = @('-S', "localhost:$Port", '-t', $DocumentRoot)
    Start-Process -FilePath $PhpPath -ArgumentList $arguments -WorkingDirectory $WorkingDirectory | Out-Null
}

function Start-Service {
    param(
        [string]$PhpPath,
        [hashtable]$Service
    )

    $servicePath = Join-Path $root "backend\$($Service.Name)"
    if (Test-TcpPort -Port $Service.Port) {
        if (Test-ServiceHealth -Name $Service.Name -Port $Service.Port) {
            Write-Host "$($Service.Name) ya esta activo en el puerto $($Service.Port)."
            return
        }
        throw "El puerto $($Service.Port) ya esta ocupado por otro proceso o servicio no saludable. No se detuvo ningun proceso."
    }

    Start-PhpServer -PhpPath $PhpPath -WorkingDirectory $servicePath -Port $Service.Port -DocumentRoot 'public'
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        Start-Sleep -Milliseconds 500
        if (Test-ServiceHealth -Name $Service.Name -Port $Service.Port) {
            Write-Host "$($Service.Name) listo en http://localhost:$($Service.Port)"
            return
        }
    }

    throw "$($Service.Name) no respondio correctamente en /health. Revisa la ventana del servicio y la configuracion."
}

function Start-Frontend {
    param([string]$PhpPath)

    $port = 8080
    $frontendPath = Join-Path $root 'frontend\frontend-restaurante'
    if (Test-TcpPort -Port $port) {
        $frontendError = $null
        try {
            $page = Invoke-WebRequest -Uri 'http://localhost:8080/index.html' -TimeoutSec 2 -UseBasicParsing
            if ($page.StatusCode -eq 200 -and $page.Content -match '<title>Yad - Iniciar') {
                Write-Host 'Frontend ya esta activo en el puerto 8080.'
                return
            }
        }
        catch {
            $frontendError = $_.Exception.Message
        }
        throw "El puerto 8080 esta ocupado por otro proceso y no sirve el frontend esperado. No se detuvo ningun proceso. $frontendError"
    }

    Start-PhpServer -PhpPath $PhpPath -WorkingDirectory $frontendPath -Port $port -DocumentRoot '.'
    $frontendError = $null
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        Start-Sleep -Milliseconds 500
        try {
            $page = Invoke-WebRequest -Uri 'http://localhost:8080/index.html' -TimeoutSec 2 -UseBasicParsing
            if ($page.StatusCode -eq 200 -and $page.Content -match '<title>Yad - Iniciar') {
                Write-Host 'Frontend listo en http://localhost:8080'
                return
            }
        }
        catch {
            $frontendError = $_.Exception.Message
        }
    }

    throw "El frontend no respondio correctamente en el puerto 8080. $frontendError"
}

try {
    $phpPath = Get-PhpPath
    $phpVersion = & $phpPath -r 'echo PHP_VERSION;'
    if ($LASTEXITCODE -ne 0 -or [version]$phpVersion -lt [version]'8.0') {
        throw "Se requiere PHP 8.0 o superior. Version detectada: $phpVersion"
    }
    Write-Host "PHP ${phpVersion}: $phpPath"

    Ensure-EnvironmentFiles

    if ($Mode -eq 'Install') {
        Install-ComposerDependencies -PhpPath $phpPath
        Import-DatabaseSetup
        Write-Host 'Instalacion completada.'
        exit 0
    }

    $missingDependencies = $false
    foreach ($service in $services) {
        if (-not (Test-Path (Join-Path $root "backend\$($service.Name)\vendor\autoload.php"))) {
            $missingDependencies = $true
        }
    }
    if ($missingDependencies) {
        Write-Host 'Faltan dependencias Composer; se instalaran ahora.'
        Install-ComposerDependencies -PhpPath $phpPath
    }

    foreach ($service in $services) {
        Start-Service -PhpPath $phpPath -Service $service
    }
    Start-Frontend -PhpPath $phpPath

    Write-Host ''
    Write-Host 'Sistema listo: http://localhost:8080'
    Start-Process 'http://localhost:8080'
}
catch {
    Write-Error $_
    exit 1
}
