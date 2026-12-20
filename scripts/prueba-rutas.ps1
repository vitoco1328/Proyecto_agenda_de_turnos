
# Ejecutar desde la raíz del proyecto con agenda-turnos-web en estado activo.
$ErrorActionPreference = 'Stop'
$BaseUrl = 'http://localhost:8080'
$Container = 'agenda-turnos-web'
$EvidenceDir = Join-Path (Get-Location) 'evidencias'
$LogPath = Join-Path $EvidenceDir 'docker-logs-rutas.txt'

if (-not (Test-Path $EvidenceDir)) {
    New-Item -ItemType Directory -Path $EvidenceDir | Out-Null
}

function Test-Route([string]$Path, [int]$ExpectedStatus) {
    $url = "$BaseUrl$Path"
    try {
        $response = Invoke-WebRequest -Uri $url -Method Get -UseBasicParsing -TimeoutSec 10
        $status = [int]$response.StatusCode
    }
    catch {
        # En Windows PowerShell 5.1, Invoke-WebRequest lanza una excepción para HTTP 404.
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
        } else {
            throw
        }
    }
    Write-Host ("{0} -> HTTP {1} (esperado: {2})" -f $Path, $status, $ExpectedStatus)
    if ($status -ne $ExpectedStatus) {
        throw "Estado HTTP inesperado para $Path."
    }
}

Test-Route '/' 200
Test-Route '/verificacion.html' 200
Test-Route '/ruta-inexistente' 404

Write-Host "`n--- Logs recientes del contenedor $Container ---" -ForegroundColor Cyan
$logLines = @(& cmd.exe /d /c "docker logs --since 10m --timestamps $Container 2>&1")
$dockerExitCode = $LASTEXITCODE
$logLines | ForEach-Object { Write-Output $_ }
$logLines | Set-Content -LiteralPath $LogPath -Encoding UTF8
if ($dockerExitCode -ne 0) {
    throw 'No fue posible leer los logs del contenedor.'
}
Write-Host "`nCopia de logs guardada en: $LogPath" -ForegroundColor Green
