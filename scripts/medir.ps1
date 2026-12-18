# Actividad 4: captura tres lecturas puntuales de docker stats y exporta un CSV.
# Ejecutar desde la raíz del proyecto, inmediatamente después de docker compose up -d --build.
$ErrorActionPreference = 'Stop'
$Container = 'agenda-turnos-web'
$MainUrl = 'http://localhost:8080/'
$EvidenceDir = Join-Path (Get-Location) 'evidencias'
$CsvPath = Join-Path $EvidenceDir 'stats-mediciones.csv'

if (-not (Test-Path $EvidenceDir)) {
    New-Item -ItemType Directory -Path $EvidenceDir | Out-Null
}
if (Test-Path $CsvPath) {
    Remove-Item $CsvPath -Force
}

function Get-OptionalStat($StatsObject, [string]$PropertyName) {
    # Algunas plataformas no exponen MEM % o PIDs en docker stats.
    $property = $StatsObject.PSObject.Properties[$PropertyName]
    if ($null -eq $property -or [string]::IsNullOrWhiteSpace([string]$property.Value)) {
        return 'N/D (no disponible en esta plataforma)'
    }
    return [string]$property.Value
}

function Get-ContainerStats([string]$Label) {
    $capturedAt = Get-Date
    Write-Host "`n=== $Label | $($capturedAt.ToString('yyyy-MM-dd HH:mm:ss zzz')) ===" -ForegroundColor Cyan
    # La plantilla json permite conservar los valores de Docker sin reinterpretarlos.
    $raw = docker stats --no-stream --format '{{json .}}' $Container
    if ($LASTEXITCODE -ne 0 -or -not $raw) {
        throw "No fue posible obtener docker stats para $Container. Verifica que el contenedor esté activo."
    }
    $stats = $raw | ConvertFrom-Json
    $record = [pscustomobject]@{
        Medicion = $Label
        FechaHora = $capturedAt.ToString('yyyy-MM-dd HH:mm:ss zzz')
        Contenedor = $stats.Name
        CPU = $stats.CPUPerc
        Memoria_Uso_Limite = $stats.MemUsage
        Memoria_Porcentaje = Get-OptionalStat $stats 'MemPerc'
        Red_IO = $stats.NetIO
        Bloque_IO = $stats.BlockIO
        PIDs = Get-OptionalStat $stats 'PIDs'
    }
    $record | Format-List
    $record | Export-Csv -Path $CsvPath -NoTypeInformation -Append -Encoding UTF8
}

# M1: lectura inicial. Ejecuta este script inmediatamente luego de iniciar el contenedor.
Get-ContainerStats 'M1 - Recién iniciado'

# Genera la carga mínima solicitada: 20 solicitudes secuenciales a la página principal.
Write-Host "`nGenerando 20 solicitudes HTTP GET a $MainUrl ..." -ForegroundColor Yellow
for ($i = 1; $i -le 20; $i++) {
    $response = Invoke-WebRequest -Uri $MainUrl -Method Get -UseBasicParsing -TimeoutSec 10
    if ([int]$response.StatusCode -ne 200) {
        throw "La solicitud $i devolvió HTTP $($response.StatusCode); se esperaba 200."
    }
    Write-Host ("Solicitud {0}: HTTP {1}" -f $i, $response.StatusCode)
}

# M2: lectura inmediatamente después de completar las 20 solicitudes.
Get-ContainerStats 'M2 - Después de 20 solicitudes'

# M3: permite observar el contenedor tras 60 segundos sin nuevas solicitudes.
Write-Host "`nEsperando 60 segundos sin generar solicitudes adicionales..." -ForegroundColor Yellow
Start-Sleep -Seconds 60
Get-ContainerStats 'M3 - Después de 60 segundos sin solicitudes'

Write-Host "`nMediciones finalizadas. Archivo CSV: $CsvPath" -ForegroundColor Green
Write-Host 'Adjunta el CSV y una captura de la consola en el informe. No sustituyas valores por ejemplos.'
