[CmdletBinding()]
param(
    [string] $CarpetaWallet,
    [string] $Servicio = 'basedatosfidelitas_high',
    [string] $UsuarioOracle = 'SISTEMA_CITAS_MEDICAS'
)

$ErrorActionPreference = 'Stop'

if (-not $CarpetaWallet) {
    $CarpetaWallet = Read-Host 'Ruta de la carpeta extraida del wallet Oracle'
}

$CarpetaWallet = $CarpetaWallet.Trim().Trim('"')
if (-not $CarpetaWallet -or
    -not (Test-Path -LiteralPath (Join-Path $CarpetaWallet 'tnsnames.ora') -PathType Leaf)) {
    throw 'La carpeta del wallet debe contener tnsnames.ora. Extrae el ZIP del wallet e indica esa carpeta.'
}

$CarpetaWallet = (Resolve-Path -LiteralPath $CarpetaWallet).Path
$patronServicio = '^\s*' + [regex]::Escape($Servicio) + '\s*='
if (-not (Select-String -LiteralPath (Join-Path $CarpetaWallet 'tnsnames.ora') -Pattern $patronServicio -Quiet)) {
    throw "El servicio '$Servicio' no aparece en tnsnames.ora. Indica el alias de SQL Developer mediante -Servicio."
}

$opciones = @{
    TNS_ADMIN = $CarpetaWallet
    DB_URL = "jdbc:oracle:thin:@$Servicio"
    DB_USER = $UsuarioOracle
}

$clave = Read-Host "Contrasena Oracle de $UsuarioOracle" -AsSecureString
if ($clave.Length -eq 0) {
    throw 'La contrasena de Oracle es obligatoria.'
}

$opciones.DB_PASSWORD = [System.Net.NetworkCredential]::new('', $clave).Password
$anteriores = @{}
$codigoMaven = 0

Push-Location $PSScriptRoot
try {
    foreach ($nombre in $opciones.Keys) {
        $anteriores[$nombre] = [Environment]::GetEnvironmentVariable($nombre, 'Process')
        [Environment]::SetEnvironmentVariable($nombre, $opciones[$nombre], 'Process')
    }

    Write-Host 'Panel del proyecto en http://localhost:8080 cuando Spring Boot termine de iniciar.'
    & .\mvnw.cmd spring-boot:run
    $codigoMaven = $LASTEXITCODE
} finally {
    foreach ($nombre in $anteriores.Keys) {
        [Environment]::SetEnvironmentVariable($nombre, $anteriores[$nombre], 'Process')
    }
    $opciones.Remove('DB_PASSWORD')
    $clave.Dispose()
    Pop-Location
}

exit $codigoMaven
