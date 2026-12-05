param([string]$Device = 'emulator-5554',
  [ValidateSet('Precise','Approximate')][string]$Accuracy = 'Precise',
  [string]$EvidenceName = '',
  [ValidateRange(0,99)][int]$ExpectedApi = 0)
# D-279/D-289: owned-emulator authorized-access fixtures, never permission UI.
$ErrorActionPreference = 'Stop'
if ($Device -notmatch '^emulator-\d+$') { throw 'This fixture supports an Android emulator only.' }
if ($EvidenceName -and $EvidenceName -notmatch '^phase07-[a-z0-9-]+$') { throw 'A bounded phase07 evidence name is required.' }
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb = 'D:/Android/sdk/platform-tools/adb.exe'
$package = 'ir.mci.mygame.p2e'
$evidence = Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$evidenceName = if ($EvidenceName) { $EvidenceName } elseif ($Accuracy -eq 'Approximate') { 'phase07-location-coarse' } else { 'phase07-location' }
$ordinary = Join-Path $projectRoot ('build/product-verification/'+$evidenceName+'-ordinary.apk')
$apk = Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
function AdbChecked([string[]]$Arguments) {
  $output = & $adb -s $Device @Arguments 2>&1
  if ($LASTEXITCODE -ne 0) { throw ('Android test command failed: ' + ($Arguments -join ' ') + ' : ' + ($output -join ' ')) }
  return $output
}
if ((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1') { throw 'Target is not an emulator.' }
$actualApi = [int](AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim()
if ($ExpectedApi -ne 0 -and $actualApi -ne $ExpectedApi) { throw "Expected Android API $ExpectedApi but observed $actualApi; no package or permission change performed." }
$androidRelease = (AdbChecked @('shell','getprop','ro.build.version.release')).Trim()
$androidAbi = (AdbChecked @('shell','getprop','ro.product.cpu.abi')).Trim()
if ($actualApi -eq 28 -and (AdbChecked @('shell','am','get-current-user')).Trim() -ne '0') { throw 'The API28 fixture requires the owned default user0.' }
. (Join-Path $PSScriptRoot 'location_permission_snapshot.ps1')
Push-Location $projectRoot
$before = @{}
$beforeFlags = @{}
$permissionSamples = @()
$geoJob = $null
$prepared = $false
$passed = $false
try {
  # Rebuild the ordinary entrypoint first; the test host must never be left installed.
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence ($evidenceName+'-final-product-build.log')) 2>&1
  if ($LASTEXITCODE -ne 0) { throw 'Ordinary product build failed.' }
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  AdbChecked -Arguments @('install','-r',$ordinary) | Out-Null
  foreach ($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')) {
    $state = $null
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
      $dump = (AdbChecked -Arguments @('shell','dumpsys','package',$package)) -join "`n"
      $state = ReadSettingsLocationPermission $dump $permission $actualApi
      if ($null -ne $state) { break }
      # Newly declared permission metadata may publish just after install returns.
      Start-Sleep -Milliseconds 250
    }
    if ($null -eq $state) { throw 'Could not snapshot declared location permission.' }
    $granted = $state.granted
    $flags = $state.flags
    if (-not $granted -and $flags -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED') { throw 'An existing permission choice prevents using the unconfigured emulator fixture.' }
    $before[$permission] = $granted
    $beforeFlags[$permission] = (($flags -split '\|' | ForEach-Object {$_.Trim()} | Where-Object {$_} | Sort-Object) -join '|')
  }
  if ($Accuracy -eq 'Approximate' -and $before['ACCESS_FINE_LOCATION']) { throw 'Coarse-only test cannot revoke an existing precise grant.' }
  $prepared = $true
  foreach ($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')) {
    if ($Accuracy -eq 'Approximate' -and $permission -eq 'ACCESS_FINE_LOCATION') { continue }
    if (-not $before[$permission]) { AdbChecked @('shell','pm','grant',$package,('android.permission.'+$permission)) | Out-Null }
  }
  # This is a public fixture coordinate. No physical-device or personal fix is read.
  $geoJob = Start-Job -ArgumentList $adb,$Device,$package -ScriptBlock {
    param($testAdb,$testDevice,$testPackage)
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while ($timer.Elapsed.TotalSeconds -lt 600) {
      & $testAdb -s $testDevice emu geo fix 51.395 35.756 | Out-Null
      $snapshot = (& $testAdb -s $testDevice shell dumpsys package $testPackage) -join "`n"
      $coarse = [regex]::Match($snapshot,'ACCESS_COARSE_LOCATION: granted=(true|false)')
      $fine = [regex]::Match($snapshot,'ACCESS_FINE_LOCATION: granted=(true|false)')
      if ($coarse.Success -and $fine.Success) {
        [pscustomobject]@{coarse=$coarse.Groups[1].Value -eq 'true';fine=$fine.Groups[1].Value -eq 'true'}
      }
      Start-Sleep -Seconds 2
    }
  }
  & flutter test integration_test/settings_phase07_location_test.dart -d $Device --no-pub --no-uninstall --dart-define=BACKEND_MODE=fake ('--dart-define=SETTINGS_LOCATION_ACCURACY='+$Accuracy.ToLowerInvariant()) --reporter expanded > (Join-Path $evidence ($evidenceName+'-native.log')) 2>&1
  $passed = $LASTEXITCODE -eq 0
} finally {
  if ($null -ne $geoJob) {
    Stop-Job -Job $geoJob
    $permissionSamples = @(Receive-Job -Job $geoJob)
    Remove-Job -Job $geoJob
    if ($Accuracy -eq 'Approximate' -and
        ((@($permissionSamples | Where-Object {$_.coarse -and -not $_.fine}).Count -eq 0) -or
         (@($permissionSamples | Where-Object {$_.fine}).Count -gt 0))) { $passed = $false }
  }
  if ($prepared) {
    # Flutter's device-test cleanup may remove its host package. Restore the
    # ordinary manifest before restoring permission state, including on failure.
    AdbChecked -Arguments @('install','-r',$ordinary) | Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    # Reconcile package metadata after Flutter's host cleanup/install completes.
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
      $restoredDump = (AdbChecked -Arguments @('shell','dumpsys','package',$package)) -join "`n"
      if ($null -ne (ReadSettingsLocationPermission $restoredDump 'ACCESS_FINE_LOCATION' $actualApi)) { break }
      Start-Sleep -Milliseconds 250
    }
    foreach ($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')) {
      if ($before[$permission]) { AdbChecked -Arguments @('shell','pm','grant',$package,('android.permission.'+$permission)) | Out-Null }
    }
    # Revoke fine first, preserving Android's coarse/fine dependency.
    foreach ($permission in @('ACCESS_FINE_LOCATION','ACCESS_COARSE_LOCATION')) {
      if (-not $before[$permission]) { AdbChecked -Arguments @('shell','pm','revoke',$package,('android.permission.'+$permission)) | Out-Null }
    }
    $afterDump = (AdbChecked @('shell','dumpsys','package',$package)) -join "`n"
    $after = @{}
    $afterFlags = @{}
    foreach ($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')) {
      $state = ReadSettingsLocationPermission $afterDump $permission $actualApi
      if ($null -eq $state) { throw 'Could not verify restored permission.' }
      $after[$permission] = $state.granted
      if ($after[$permission] -ne $before[$permission]) { throw 'Location permission restoration mismatch.' }
      $afterFlags[$permission] = $state.flags
      if ($afterFlags[$permission] -ne $beforeFlags[$permission]) { throw 'Location permission flags restoration mismatch.' }
    }
    $entries = AdbChecked @('shell','pm','path',$package)
    $installed = (($entries | Where-Object { $_ -match '^package:.*/base.apk$' } | Select-Object -First 1) -replace '^package:','').Trim()
    if ($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$') { throw 'Unexpected installed APK path.' }
    $deviceHash = ((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    $hostHash = (Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($deviceHash -ne $hostHash) { throw 'Ordinary APK restoration mismatch.' }
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');entrypoint='lib/main.dart';hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;automaticFrameworkUninstallEnabled=$false;forcedForeground=$false;device=$Device;androidApi=$actualApi;androidRelease=$androidRelease;androidAbi=$androidAbi;expectedApi=$ExpectedApi;accuracyFixture=$Accuracy;permissionFixture='pre-granted owned Android emulator; no OS permission UI action';before=$before;after=$after;beforeFlags=$beforeFlags;afterFlags=$afterFlags;coarseOnlySamples=@($permissionSamples | Where-Object {$_.coarse -and -not $_.fine}).Count;fineGrantedSamples=@($permissionSamples | Where-Object {$_.fine}).Count;nativeAcquisitionPassed=$passed;permissionPromptAcceptance='NOT_RUN';systemLocationSwitchChanged=$false;testProviderAdded=$false;emulatorFix='public development fixture'} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $evidence ($evidenceName+'-native-verdict.json')) -Encoding utf8
  }
  Pop-Location
}
if (-not $passed) { throw ('Native acquisition did not pass; see '+$evidenceName+'-native.log.') }
Write-Output ('Android '+$Accuracy+' foreground acquisition passed. Ordinary APK, prior grants and flags restored; prompt UI not certified.')
