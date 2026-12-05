param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5554')
$ErrorActionPreference='Stop'
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-06'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot 'build/product-verification/phase06-legal-ordinary.apk'
$runId=[guid]::NewGuid().ToString('N')
function AdbChecked([string[]]$Arguments){
  $result=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments -join ' '))}
  return $result
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Owned emulator required.'}
$api=(AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim()
$prepared=$false;$passed=$false;$driverResult=$null
Push-Location $projectRoot
try {
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence 'phase06-legal-native-product-build.log') 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary product build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  $prepared=$true
  & flutter drive --driver=test_driver/settings_legal_driver.dart --target=integration_test/settings_phase06_legal_test.dart -d $Device --no-pub --keep-app-running ('--dart-define=SETTINGS_LEGAL_RUN='+$runId) > (Join-Path $evidence 'phase06-legal-native.log') 2>&1
  $nativeExit=$LASTEXITCODE
  $driverPath=Join-Path $evidence 'phase06-legal-native-driver.json'
  if(Test-Path -LiteralPath $driverPath){$driverResult=Get-Content -LiteralPath $driverPath -Raw|ConvertFrom-Json}
  $passed=$nativeExit -eq 0 -and $null -ne $driverResult -and $driverResult.runId -eq $runId
} finally {
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package)|Out-Null
    AdbChecked @('install','-r',$ordinary)|Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((AdbChecked @('shell','pm','path',$package)|Where-Object {$_ -match '^package:.*/base.apk$'}|Select-Object -First 1)-replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
    $hostHash=(Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed))-split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;device=$Device;api=$api;nativeLegalScenarioPassed=$passed;scenarios=1;driver=$driverResult;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;automaticFrameworkUninstallEnabled=$false;permissionMutation=$false;productionLegalPolicyCertified=$false;finalVisualAccepted=$false;iosVerified=$false;phaseGate='IN_PROGRESS'}|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $evidence 'phase06-legal-native-verdict.json') -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native Legal scenario did not pass; see retained log.'}
Write-Output 'Android Legal full-document and caller-return scenario passed; ordinary APK restored.'
