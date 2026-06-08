# Build a release APK and copy it to dist/apk/ for sideloading on any Android phone.
param(
    [string]$RoutingUrl = ''
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

$defineArgs = @()
if ($RoutingUrl) {
    $defineArgs += "--dart-define=RYDAR_ROUTING_BASE_URL=$RoutingUrl"
    Write-Host "Routing server: $RoutingUrl" -ForegroundColor Cyan
}

$SupabaseEnvFile = Join-Path $Root 'env\supabase.local.json'
if (Test-Path $SupabaseEnvFile) {
    $sb = Get-Content $SupabaseEnvFile -Raw | ConvertFrom-Json
    if ($sb.SUPABASE_URL) {
        $defineArgs += "--dart-define=SUPABASE_URL=$($sb.SUPABASE_URL)"
        Write-Host 'Supabase URL loaded from env/supabase.local.json' -ForegroundColor Cyan
    }
    if ($sb.SUPABASE_ANON_KEY) {
        $defineArgs += "--dart-define=SUPABASE_ANON_KEY=$($sb.SUPABASE_ANON_KEY)"
        Write-Host 'Supabase anon key loaded from env/supabase.local.json' -ForegroundColor Cyan
    }
} else {
    Write-Host 'No env/supabase.local.json — cloud auth disabled in this APK.' -ForegroundColor Yellow
}

flutter build apk --release @defineArgs

$versionLine = (Select-String -Path (Join-Path $Root 'pubspec.yaml') -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value.Trim()
$versionSlug = $versionLine -replace '\+', '-build'
$outDir = Join-Path $Root 'dist\apk'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$sourceApk = Join-Path $Root 'build\app\outputs\flutter-apk\app-release.apk'
$destApk = Join-Path $outDir "rydar-$versionSlug-release.apk"
$latestApk = Join-Path $outDir 'rydar-latest-release.apk'

Copy-Item -Path $sourceApk -Destination $destApk -Force
Copy-Item -Path $sourceApk -Destination $latestApk -Force

Write-Host ''
Write-Host "APK ready:" -ForegroundColor Green
Write-Host "  $destApk"
Write-Host "  $latestApk"
Write-Host ''
Write-Host 'Install on a phone: copy the APK, open it, allow unknown sources if prompted.' -ForegroundColor DarkGray
