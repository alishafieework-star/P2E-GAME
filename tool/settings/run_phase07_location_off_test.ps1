param([string]$Device='emulator-5554')
# D-291: scoped owned-emulator failure fixture; no permission grant or prompt action.
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments -join ' '))}
  return $output
}
function PermissionSnapshot {
  $dump=''
  # Permission metadata can publish shortly after integration-host replacement.
  for($attempt=0;$attempt -lt 40;$attempt++){
    $dump=(AdbChecked @('shell','dumpsys','package',$package)) -join "`n"
    if($dump -match 'ACCESS_COARSE_LOCATION: granted=' -and $dump -match 'ACCESS_FINE_LOCATION: granted='){break}
    Start-Sleep -Milliseconds 250
  }
  $snapshot=[ordered]@{}
  foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
    $match=[regex]::Match($dump,('android.permission.'+$permission+': granted=(true|false), flags=\[([^\]]*)\]'))
    if(-not $match.Success){throw 'Could not snapshot location permission.'}
    $snapshot[$permission]=[ordered]@{granted=$match.Groups[1].Value -eq 'true';flags=(($match.Groups[2].Value -split '\|' | ForEach-Object {$_.Trim()} | Where-Object {$_} | Sort-Object) -join '|')}
  }
  return $snapshot
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Target is not an emulator.'}
$userId=(AdbChecked @('shell','am','get-current-user')).Trim()
if($userId -notmatch '^\d+$'){throw 'Unexpected emulator user.'}
$before=PermissionSnapshot
foreach($entry in $before.Values){
  if($entry.granted -or $entry.flags -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED'){throw 'Existing location choice prevents using the clean emulator fixture.'}
}
$locationBefore=(AdbChecked @('shell','cmd','location','is-location-enabled','--user',$userId)).Trim()
if($locationBefore -notin @('true','false')){throw 'Unknown Location switch state.'}
$nativePassed=$false
$failureReason=$null
Push-Location $projectRoot
try{
  AdbChecked @('shell','cmd','location','set-location-enabled','false','--user',$userId) | Out-Null
  if((AdbChecked @('shell','cmd','location','is-location-enabled','--user',$userId)).Trim() -ne 'false'){throw 'Services-off fixture did not apply.'}
  & (Join-Path $PSScriptRoot 'run_phase07_raster_checks.ps1') -Device $Device -EvidenceName phase07-location-off -Scenario location_off
  $nativePassed=$true
}catch{
  $failureReason=$_.Exception.Message
}finally{
  $locationAfterTest=(AdbChecked @('shell','cmd','location','is-location-enabled','--user',$userId)).Trim()
  # Restore the original OS state even when build, test or assertions failed.
  AdbChecked @('shell','cmd','location','set-location-enabled',$locationBefore,'--user',$userId) | Out-Null
  $locationRestored=(AdbChecked @('shell','cmd','location','is-location-enabled','--user',$userId)).Trim()
  $after=PermissionSnapshot
  $permissionsUnchanged=($before | ConvertTo-Json -Depth 5 -Compress) -ceq ($after | ConvertTo-Json -Depth 5 -Compress)
  $restorationPassed=$locationRestored -eq $locationBefore -and $permissionsUnchanged
  [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');decision='D-291';nativeScenarioPassed=$nativePassed;failureReason=$failureReason;locationBefore=$locationBefore;locationAfterTest=$locationAfterTest;locationRestored=$locationRestored;permissionsBefore=$before;permissionsAfter=$after;restorationPassed=$restorationPassed;permissionGrantOrPromptAction='NONE';testProviderAdded=$false;appOpsChanged=$false;osLocationAcquisitionCertified=$false;scope='Actual services-off native error/Retry and manual authenticated Save/caller return';ordinaryApkVerdict='phase07-location-off-native-verdict.json';phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath (Join-Path $evidence 'phase07-location-off-state-verdict.json') -Encoding utf8
  Pop-Location
}
if(-not $restorationPassed){throw 'OS Location or permission state restoration mismatch.'}
if($locationAfterTest -ne 'false'){throw 'Location was unexpectedly enabled during the fixture.'}
if(-not $nativePassed){throw ('Services-off native scenario failed: '+$failureReason)}
Write-Output 'Services-off error/Manual Save passed; Location switch, grants/flags and ordinary APK restored.'
