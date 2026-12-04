# Builds, installs and starts the debug app on the connected Android phone with the
# Dart VM service on a fixed port and no auth token, then forwards that port to this PC.
#
# Why: some phones (e.g. vivo) mask URLs in logcat as "*****", so `flutter run` and the
# VS Code Run button never learn the VM service address and hang (white screen, no hot
# reload). With a fixed port we know the address, and `flutter attach --debug-url` can connect.
#
# Usage (terminal):
#   powershell -ExecutionPolicy Bypass -File tool/start_on_android_device.ps1
#   flutter attach --debug-url http://127.0.0.1:8181/
# In VS Code: pick the "Flutter (Android, fixed VM port)" launch configuration.

#
# Local backend: -ApiBaseUrl http://localhost:8080/api (also sets up `adb reverse` for port 8080).

param(
    [int]$Port = 8181,
    [switch]$SkipBuild,
    [string]$ApiBaseUrl
)

$ErrorActionPreference = 'Stop'
$package = 'com.medicore.app'

Set-Location (Join-Path $PSScriptRoot '..')

$devices = @(adb devices | Select-Object -Skip 1 | Where-Object { $_ -match '\tdevice$' } | ForEach-Object { ($_ -split '\t')[0] })
if ($devices.Count -eq 0) { throw 'No Android device connected (check `adb devices`).' }
if ($devices.Count -gt 1) { throw "More than one device connected: $($devices -join ', '). Disconnect extras (e.g. adb disconnect <ip:port>)." }
$serial = $devices[0]
Write-Host "Device: $serial"

if ($ApiBaseUrl -match '^https?://localhost:(\d+)') {
    adb -s $serial reverse "tcp:$($Matches[1])" "tcp:$($Matches[1])" | Out-Null
    Write-Host "adb reverse tcp:$($Matches[1]) -> this PC"
}

if (-not $SkipBuild) {
    $buildArgs = @('build', 'apk', '--debug')
    if ($ApiBaseUrl) { $buildArgs += "--dart-define=API_BASE_URL=$ApiBaseUrl"; Write-Host "API base URL: $ApiBaseUrl" }
    flutter @buildArgs
    if ($LASTEXITCODE -ne 0) { throw 'flutter build apk --debug failed' }
    adb -s $serial install -r -t build/app/outputs/flutter-apk/app-debug.apk
    if ($LASTEXITCODE -ne 0) { throw 'adb install failed' }
}

adb -s $serial shell am force-stop $package
adb -s $serial shell am start -n "$package/.MainActivity" `
    --ez enable-dart-profiling true `
    --ei vm-service-port $Port `
    --ez disable-service-auth-codes true
if ($LASTEXITCODE -ne 0) { throw 'Failed to start the app' }

adb -s $serial forward "tcp:$Port" "tcp:$Port" | Out-Null

# Wait until the VM service answers.
for ($i = 0; $i -lt 30; $i++) {
    try {
        Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 "http://127.0.0.1:$Port/getVM" | Out-Null
        Write-Host "VM service ready at http://127.0.0.1:$Port/"
        exit 0
    } catch { Start-Sleep -Milliseconds 500 }
}
throw "VM service did not answer on port $Port"
