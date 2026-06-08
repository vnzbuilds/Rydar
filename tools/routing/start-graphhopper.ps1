# Start self-hosted GraphHopper for RYDAR motorcycle routing.
#
# Usage:
#   .\start-graphhopper.ps1
#   .\start-graphhopper.ps1 -Region Full
#   .\start-graphhopper.ps1 -Logs

param(
    [ValidateSet('Ncr', 'Full')]
    [string]$Region = 'Ncr',
    [switch]$Logs
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$DataDir = Join-Path $PSScriptRoot 'graphhopper-data'
$MapFile = Join-Path $DataDir 'map.osm.pbf'
$ConfigFile = Join-Path $DataDir 'config.yml'

if (-not (Test-Path $ConfigFile)) {
    throw "Missing config: $ConfigFile"
}

if (-not (Test-Path $MapFile)) {
    New-Item -ItemType Directory -Force -Path $DataDir | Out-Null

    if ($Region -eq 'Full') {
        Write-Host 'Downloading full Philippines OSM (~600 MB)...' -ForegroundColor Yellow
        Invoke-WebRequest `
            -Uri 'https://download.geofabrik.de/asia/philippines-latest.osm.pbf' `
            -OutFile $MapFile
    } else {
        Write-Host 'Downloading Metro Manila OSM extract (BBBike)...' -ForegroundColor Yellow
        try {
            Invoke-WebRequest `
                -Uri 'https://download.bbbike.org/osm/bbbike/Manila/Manila.osm.pbf' `
                -OutFile $MapFile
        } catch {
            Write-Warning 'BBBike download failed; using Geofabrik Philippines + NCR bbox extract.'
            $phFile = Join-Path $DataDir 'philippines-latest.osm.pbf'
            if (-not (Test-Path $phFile)) {
                Write-Host 'Downloading Philippines OSM...' -ForegroundColor Yellow
                Invoke-WebRequest `
                    -Uri 'https://download.geofabrik.de/asia/philippines-latest.osm.pbf' `
                    -OutFile $phFile
            }
            docker run --rm `
                -v "${DataDir}:/data" `
                ghcr.io/osmcode/osmium-tool:latest `
                extract -b 120.90,14.35,121.15,14.85 /data/philippines-latest.osm.pbf -o /data/map.osm.pbf --overwrite
        }
    }
} else {
    Write-Host "Using existing map: $MapFile" -ForegroundColor Green
}

Write-Host 'Starting GraphHopper (first import may take 10-30 min for NCR)...' -ForegroundColor Cyan
docker compose up -d

$ip = (
    Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object {
        $_.IPAddress -notlike '127.*' -and
        $_.IPAddress -notlike '169.254.*'
    } |
    Select-Object -First 1 -ExpandProperty IPAddress
)
if (-not $ip) { $ip = '127.0.0.1' }
$lanUrl = "http://${ip}:8989"

Write-Host ''
Write-Host 'GraphHopper:' -ForegroundColor Green
Write-Host '  Local: http://localhost:8989'
Write-Host "  Phone: $lanUrl"
Write-Host ''
Write-Host 'Install RYDAR with routing URL:' -ForegroundColor Cyan
Write-Host "  .\run.ps1 -InstallOnly -RoutingUrl $lanUrl"
Write-Host ''
Write-Host 'Health (after import finishes): curl http://localhost:8989/health'

if ($Logs) {
    docker compose logs -f graphhopper
}
