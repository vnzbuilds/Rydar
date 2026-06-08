# Build and install RYDAR on Android (Oppo/ColorOS-safe).
param(
    [switch]$Release,
    [switch]$DebugBuild,
    [switch]$InstallOnly,
    [string]$RoutingUrl = ''
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$Adb = Join-Path $env:LOCALAPPDATA 'Android\sdk\platform-tools\adb.exe'
if (-not (Test-Path $Adb)) {
    Write-Error "adb not found at $Adb"
}

$DeviceLine = (& $Adb devices | Select-String "`tdevice$" | Select-Object -First 1)
if (-not $DeviceLine) {
    Write-Error 'No Android device detected.'
}
$DeviceId = ($DeviceLine -split "`t")[0]

$defineArgs = @()
if ($RoutingUrl) {
    $defineArgs += "--dart-define=RYDAR_ROUTING_BASE_URL=$RoutingUrl"
    Write-Host "Routing server: $RoutingUrl" -ForegroundColor Cyan
}

$SupabaseEnvFile = Join-Path (Split-Path $PSScriptRoot -Parent) 'env\supabase.local.json'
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
}

if ($DebugBuild) {
    flutter build apk --debug @defineArgs
    $Apk = 'build\app\outputs\flutter-apk\app-debug.apk'
} else {
    flutter build apk --release @defineArgs
    $Apk = 'build\app\outputs\flutter-apk\app-release.apk'
}

& $Adb -s $DeviceId install -r $Apk
& $Adb -s $DeviceId shell am start -n com.rydar.rydar/com.rydar.rydar.MainActivity
Write-Host "Installed and launched on $DeviceId" -ForegroundColor Green

if (-not $InstallOnly -and -not $DebugBuild -and -not $Release) {
    Write-Host 'Tip: use ..\run.ps1 for flutter run --release on Oppo devices.' -ForegroundColor DarkGray
}
