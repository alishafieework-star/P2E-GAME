param([string]$Device='emulator-5554', [string]$EvidenceName='phase07-raster',
  [ValidateSet('raster_map','backend_raster','shop_map','location_off','keyboard')][string]$Scenario='raster_map')
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$' -or $EvidenceName -notmatch '^phase07-[a-z-]+$'){throw 'Owned emulator and bounded evidence name required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot ('build/product-verification/'+$EvidenceName+'-ordinary.apk')
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments -join ' '))}
  return $output
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Target is not an emulator.'}
Push-Location $projectRoot
$prepared=$false;$passed=$false
try{
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence ($EvidenceName+'-product-build.log')) 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  $prepared=$true
  if ($Scenario -eq 'keyboard') {
    & flutter drive --driver=test_driver/settings_address_keyboard_driver.dart --target=integration_test/settings_phase07_keyboard_test.dart -d $Device --no-pub > (Join-Path $evidence ($EvidenceName+'-native.log')) 2>&1
  } else {
    & flutter test ('integration_test/settings_phase07_'+$Scenario+'_test.dart') -d $Device --no-pub --reporter expanded > (Join-Path $evidence ($EvidenceName+'-native.log')) 2>&1
  }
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
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');scenario=$Scenario;nativeRasterScenarioPassed=$passed;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;foregroundStartedAfterRestore=$false;tileSource='explicit generated test-only geometry grid';tileDelivery=$(if($Scenario -ne 'raster_map'){'cookie-authenticated loopback BFF JSON/PNG via ordinary homeBindings'}else{'explicit test source factory'});locationSource=$(if($Scenario -eq 'location_off'){'Actual native services-disabled error/Retry; no fix'}elseif($Scenario -eq 'raster_map'){'explicit test port using authenticated mock selection; not an OS fix'}else{'not exercised'});addressGateway='real authenticated loopback HTTP mock';shopPrecondition=$(if($Scenario -eq 'shop_map'){'Authenticated existing mock Shop verification setup only; no Phase08/KYC claim'}else{'not exercised'});providerDataCertified=$false;nativePermissionInteraction='NONE';phaseGate='IN_PROGRESS'} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence ($EvidenceName+'-native-verdict.json')) -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native raster scenario failed; see retained log.'}
Write-Output 'Native raster/HTTP scenario passed; ordinary APK restored. Provider data/phase acceptance remain open.'

