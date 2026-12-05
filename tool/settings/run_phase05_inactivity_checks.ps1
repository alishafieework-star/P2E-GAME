param([string]$Device='emulator-5554')
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-05'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot 'build/product-verification/phase05-inactivity-ordinary.apk'
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments -join ' '))}
  return $output
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Target is not an emulator.'}
Push-Location $projectRoot
$prepared=$false;$passed=$false
try{
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence 'phase05-inactivity-product-build.log') 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  $prepared=$true
  & flutter test integration_test/settings_phase05_inactivity_test.dart -d $Device --no-pub --reporter expanded > (Join-Path $evidence 'phase05-inactivity-native.log') 2>&1
  $passed=$LASTEXITCODE -eq 0
}finally{
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    AdbChecked @('install','-r',$ordinary) | Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((AdbChecked @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path.'}
    $hostHash=(Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');decision='D-292';nativeScenarioPassed=$passed;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;foregroundStartedAfterRestore=$false;gateway='Real cookie-authenticated loopback HTTP mock';resultLossFixture='Client wrapper discards first confirmed HTTP operation result; not a real dropped TCP packet';productionSessionExpiryCertified=$false;permissionOrSecuritySettingAction='NONE';phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $evidence 'phase05-inactivity-native-verdict.json') -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native inactivity scenario failed; see retained log.'}
Write-Output 'Native inactivity Cancel/HTTP/Retry passed; ordinary APK restored. Phase gate remains IN_PROGRESS.'
