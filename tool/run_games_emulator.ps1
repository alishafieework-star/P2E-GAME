param(
    [string]$FlutterRoot,
    [string]$AndroidSdk = $env:ANDROID_HOME,
    [string]$Avd = 'p2e_phone',
    [string]$DeviceId,
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Set-Location -LiteralPath $repoRoot
if (-not $FlutterRoot) {
    $localSdk = Join-Path $repoRoot '.dart_tool/flutter-sdk'
    if (Test-Path -LiteralPath (Join-Path $localSdk 'bin/cache/flutter_tools.snapshot')) {
        $FlutterRoot = $localSdk
    } else {
        $flutterCommand = Get-Command flutter -ErrorAction Stop
        $FlutterRoot = Split-Path (Split-Path $flutterCommand.Source -Parent) -Parent
    }
}
$FlutterRoot = [IO.Path]::GetFullPath($FlutterRoot)
if (-not $AndroidSdk) { throw 'Set ANDROID_HOME or pass -AndroidSdk.' }
$dart = Join-Path $FlutterRoot 'bin/cache/dart-sdk/bin/dart.exe'
$flutterTool = Join-Path $FlutterRoot 'bin/cache/flutter_tools.snapshot'
$adb = Join-Path $AndroidSdk 'platform-tools/adb.exe'
$emulator = Join-Path $AndroidSdk 'emulator/emulator.exe'
foreach ($binary in @($dart, $flutterTool, $adb, $emulator)) {
    if (-not (Test-Path -LiteralPath $binary)) { throw "Missing tool: $binary" }
}
$logRoot = Join-Path $repoRoot '.dart_tool/games-emulator'
New-Item -ItemType Directory -Force -Path $logRoot | Out-Null
$started = [Collections.Generic.List[Diagnostics.Process]]::new()
$previousMediaBase = $env:FAKE_MEDIA_BASE
$env:FAKE_MEDIA_BASE = 'http://10.0.2.2:8788'

function Read-Http([string]$Url) {
    try { return Invoke-WebRequest -Uri $Url -TimeoutSec 3 } catch { return $null }
}

function Ensure-Mock([int]$Port, [string]$Entry, [string]$Probe, [string]$Name) {
    $response = Read-Http $Probe
    if ($null -eq $response) {
        try {
            $listener = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() | Where-Object Port -eq $Port
        } catch {
            throw "Cannot probe $Name or inspect listening port $Port. Resolve host socket permissions before starting another mock process."
        }
        if ($listener) {
            throw "Port $Port is occupied but the mock is unreachable. Inspect its owner and socket restrictions; no existing process was stopped."
        }
        $arguments = @('--disable-dart-dev', '--packages=.dart_tool/package_config.json', $Entry)
        $process = Start-Process -FilePath $dart -ArgumentList $arguments -WorkingDirectory $repoRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $logRoot "$Name.out.log") -RedirectStandardError (Join-Path $logRoot "$Name.error.log")
        $started.Add($process)
        for ($attempt = 0; $attempt -lt 10; $attempt++) {
            Start-Sleep -Milliseconds 500
            if ($process.HasExited) { throw "$Name exited. Inspect $logRoot." }
            $response = Read-Http $Probe
            if ($null -ne $response) { break }
        }
    }
    if ($null -eq $response -or $response.StatusCode -ne 200) {
        throw "$Name did not pass its HTTP probe. Listening logs alone are not readiness."
    }
    return $response
}

try {
    & $dart --disable-dart-dev $flutterTool --version
    if ($LASTEXITCODE -ne 0) { throw 'Flutter SDK is not usable; inspect SDK write access.' }
    $catalog = Ensure-Mock 8787 'tool/fake_backend/server.dart' 'http://127.0.0.1:8787/v1/games/clash_of_clans' 'api'
    $details = $catalog.Content | ConvertFrom-Json
    if ($details.id -ne 'clash_of_clans' -or -not $details.studio.cover.url.StartsWith('http://10.0.2.2:8788/')) {
        throw 'Existing API does not match the external emulator configuration. Restart its owning terminal with FAKE_MEDIA_BASE=http://10.0.2.2:8788.'
    }
    $picture = Ensure-Mock 8788 'tool/fake_media/media_server.dart' 'http://127.0.0.1:8788/home/hero_background.jpg' 'media'
    if ($picture.RawContentLength -le 0 -or $picture.Headers['Content-Type'] -notlike 'image/*') {
        throw 'Media probe returned an empty/non-image response.'
    }
    & $adb start-server
    if ($LASTEXITCODE -ne 0) { throw 'ADB cannot start. Resolve its reported host permissions/socket error.' }
    $devices = & $adb devices
    if (-not $DeviceId) {
        $online = @($devices | Where-Object { $_ -match '^emulator-\d+\s+device\s*$' })
        if ($online.Count -eq 1) { $DeviceId = ($online[0] -split '\s+')[0] }
        elseif ($online.Count -gt 1) { throw 'Multiple emulators are online. Pass -DeviceId.' }
    }
    if (-not $DeviceId) {
        Start-Process -FilePath $emulator -ArgumentList @('-avd', $Avd, '-no-snapshot-save') -WindowStyle Normal | Out-Null
        for ($attempt = 0; $attempt -lt 60; $attempt++) {
            Start-Sleep -Seconds 2
            $devices = & $adb devices
            $online = @($devices | Where-Object { $_ -match '^emulator-\d+\s+device\s*$' })
            if ($online.Count -eq 1) { $DeviceId = ($online[0] -split '\s+')[0]; break }
            if ($online.Count -gt 1) { throw 'Multiple emulators became online. Pass -DeviceId.' }
        }
    }
    if (-not $DeviceId) { throw 'No online emulator appeared. Inspect the AVD locks and emulator output.' }
    $booted = $false
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if ((& $adb -s $DeviceId shell getprop sys.boot_completed).Trim() -eq '1') { $booted = $true; break }
        Start-Sleep -Seconds 2
    }
    if (-not $booted) { throw 'Android did not finish booting.' }
    if ($CheckOnly) { Write-Output "Host mock probes passed; Android $DeviceId is booted. Device HTTP/rendering still needs the product run."; return }
    & $dart --disable-dart-dev $flutterTool run --no-pub -d $DeviceId --dart-define-from-file=config/dev-emulator.json
    if ($LASTEXITCODE -ne 0) { throw 'Product run failed; inspect Flutter output.' }
} finally {
    $env:FAKE_MEDIA_BASE = $previousMediaBase
    foreach ($process in $started) {
        if (-not $process.HasExited) { Stop-Process -Id $process.Id }
    }
}
