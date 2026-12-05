param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5556')
# D-313: public native Location switch off, exact captured provider rollback.
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe';$package='ir.mci.mygame.p2e'
$folder=Join-Path $root 'docs/reports/setting/evidence/phase-07'
$name='phase07-legacy-location-off';$run=[guid]::NewGuid().ToString('N')
$log=Join-Path $folder ($name+'-native.log');$stderr=Join-Path $folder ($name+'-stderr.log')
$deviceOrdinary=Join-Path $root ('build/product-verification/'+$name+'-device-ordinary.apk')
$hostOrdinary=Join-Path $root ('build/product-verification/'+$name+'-host-ordinary.apk')
$hostApk=Join-Path $root 'build/app/outputs/flutter-apk/app-debug.apk'
$remoteXml='/data/local/tmp/mygame-legacy-location-'+$run+'.xml'
$ownedCache='cache/settings-location-off-'+$run
function Native([string[]]$Arguments){$r=& $adb -s $Device @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Owned Android command failed: '+($Arguments-join ' ')+'; '+($r-join ' '))};return $r}
function InstalledPath {
  $path=((Native @('shell','pm','path',$package))-replace '^package:','').Trim()
  if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path'}
  return $path
}
function PermissionSnapshot {
  $dump=(Native @('shell','dumpsys','package',$package))-join "`n";$result=@{}
  if([regex]::Matches($dump,'(?m)^\s+User \d+:.*installed=true').Count -ne 1 -or $dump -notmatch 'runtime permissions:'){throw 'Single installed user metadata required'}
  foreach($permission in @('WRITE_EXTERNAL_STORAGE','READ_EXTERNAL_STORAGE','ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
    if($dump -notmatch ('(?m)^\s+android\.permission\.'+$permission+'\s*$')){throw 'Manifest permission missing'}
    $records=[regex]::Matches($dump,('(?m)^[ \t]+android\.permission\.'+$permission+': granted=(true|false)(?:, flags=\[([^\]\r\n]*)\])?[ \t]*\r?$'))
    if($records.Count -gt 1){throw 'Ambiguous permission record'}
    if($records.Count -eq 1){
      $flags=@($records[0].Groups[2].Value-split '[|\s]+'|Where-Object {$_}|Sort-Object)
      if(@($flags|Where-Object {$_ -notin @('USER_SET','USER_FIXED')}).Count){throw 'Unknown/fixed permission state'}
      $result[$permission]=@{granted=$records[0].Groups[1].Value -eq 'true';flags=($flags-join '|')}
    }elseif($dump -match ('(?m)^\s+android\.permission\.'+$permission+':')){throw 'Malformed permission record'}
    else{$result[$permission]=@{granted=$false;flags=''}}
  }
  return $result
}
function LocationPage([string]$suffix){
  Native @('shell','am','start','-a','android.settings.LOCATION_SOURCE_SETTINGS')|Out-Null
  $destination=Join-Path $folder ($name+'-'+$suffix+'.xml')
  for($attempt=0;$attempt -lt 4;$attempt++){
    Native @('shell','uiautomator','dump',$remoteXml)|Out-Null
    Native @('pull',$remoteXml,$destination)|Out-Null
    [xml]$ui=Get-Content -Raw -LiteralPath $destination -Encoding utf8
    $switches=@($ui.SelectNodes('//node')|Where-Object {$_.'resource-id' -eq 'com.android.settings:id/switch_widget' -and $_.class -eq 'android.widget.Switch'})
    $focus=(Native @('shell','dumpsys','window')|Select-String 'mCurrentFocus').Line
    if($switches.Count -eq 1 -and $switches[0].package -eq 'com.android.settings' -and $focus -match 'com\.android\.settings/' -and $ui.SelectSingleNode('//node[@text="Use location"]') -and $ui.SelectSingleNode('//node[@text="Location"]')){return $switches[0]}
  }
  throw 'Current public Location page/switch not observed'
}
function CaptureSystem([string]$suffix){
  $remote='/data/local/tmp/mygame-legacy-location-'+$run+'.png'
  Native @('shell','screencap','-p',$remote)|Out-Null
  Native @('pull',$remote,(Join-Path $folder ($name+'-'+$suffix+'.png')))|Out-Null
  Native @('shell','rm','-f',$remote)|Out-Null
}
function ExportCaptures {
  $raw=(Native @('shell','run-as',$package,'cat',($ownedCache+'/captures.json')))-join "`n"
  $metadata=$raw|ConvertFrom-Json
  $names=@('addresses','services-off','saved')
  if($metadata.run -ne $run -or @($metadata.captures.PSObject.Properties).Count -ne 3){throw 'Capture run/count mismatch'}
  foreach($capture in $names){
    if($null -eq $metadata.captures.$capture){throw 'Missing named capture'}
    $info=[Diagnostics.ProcessStartInfo]::new($adb);$info.UseShellExecute=$false;$info.RedirectStandardOutput=$true;$info.RedirectStandardError=$true
    foreach($arg in @('-s',$Device,'exec-out','run-as',$package,'cat',($ownedCache+'/'+$capture+'.png'))){$info.ArgumentList.Add($arg)}
    $process=[Diagnostics.Process]::Start($info)
    $destination=Join-Path $folder ('runtime/'+$name+'-'+$capture+'.png');$stream=[IO.File]::Create($destination)
    try{$process.StandardOutput.BaseStream.CopyTo($stream)}finally{$stream.Dispose()}
    $process.WaitForExit();if($process.ExitCode -ne 0){throw $process.StandardError.ReadToEnd()}
    $bytes=[IO.File]::ReadAllBytes($destination)
    if($bytes.Length -lt 24 -or [Convert]::ToHexString($bytes[0..7]) -ne '89504E470D0A1A0A'){throw 'Invalid PNG export'}
  }
  $metadata|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ('runtime/'+$name+'-captures.json')) -Encoding utf8
}
function RemoveOwnedCaptures {
  if($ownedCache -notmatch '^cache/settings-location-off-[a-f0-9]{32}$'){throw 'Invalid owned cache root'}
  & $adb -s $Device shell run-as $package test -d $ownedCache 2>$null
  if($LASTEXITCODE -ne 0){return}
  $links=@(Native @('shell','run-as',$package,'find',$ownedCache,'-type','l'))
  if(($links-join '').Trim()){throw 'Capture symlink; cleanup refused'}
  $files=@(Native @('shell','run-as',$package,'find',$ownedCache,'-type','f'))
  foreach($file in $files){if($file -notmatch ('^'+[regex]::Escape($ownedCache)+'/(addresses\.png|services-off\.png|saved\.png|captures\.json)$')){throw 'Unknown capture file; cleanup refused'}}
  foreach($file in $files){Native @('shell','run-as',$package,'rm','-f',$file)|Out-Null}
  Native @('shell','run-as',$package,'rmdir',$ownedCache)|Out-Null
}
function StopOwned($process){
  $process.Refresh();if($process.HasExited){return}
  $identity=Get-CimInstance Win32_Process -Filter ('ProcessId='+$process.Id)
  if($null -eq $identity -or $identity.CommandLine -notlike ('*SETTINGS_LOCATION_OFF_RUN='+$run+'*')){throw 'Runner ownership changed; termination refused'}
  $process.Kill($true);$process.WaitForExit()
}
if((Native @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (Native @('shell','getprop','ro.build.version.sdk')).Trim() -ne '28' -or (Native @('shell','am','get-current-user')).Trim() -ne '0' -or (Native @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_settings_api28'){throw 'Named owned API28/user0 emulator required'}
$before=PermissionSnapshot;foreach($state in $before.Values){if($state.granted -or $state.flags){throw 'Existing permission choice; fresh fixture required'}}
$providersBefore=(Native @('shell','settings','get','secure','location_providers_allowed')).Trim()
if($providersBefore -ne 'gps'){throw 'This bounded owned fixture requires its known GPS-only starting state'}
$originalDeviceHash=((Native @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
$known=Get-Content -Raw -LiteralPath (Join-Path $folder 'phase07-legacy-allow-verdict.json')|ConvertFrom-Json
if(-not $known.runnerPassed -or $known.restoredApkSha256 -ne $originalDeviceHash){throw 'Expected verified ordinary API28 APK'}
$originalHostHash=(Get-FileHash -LiteralPath $hostApk).Hash.ToLowerInvariant()
$hostKnown=Get-Content -Raw -LiteralPath (Join-Path $folder 'phase07-saved-address-format-ordinary-apk.json')|ConvertFrom-Json
if(-not $hostKnown.buildAndInstallVerified -or $hostKnown.currentOrdinarySha256 -ne $originalHostHash){throw 'Expected verified current host ordinary APK'}
Native @('pull',(InstalledPath),$deviceOrdinary)|Out-Null
Copy-Item -LiteralPath $hostApk -Destination $hostOrdinary
if((Get-FileHash -LiteralPath $deviceOrdinary).Hash.ToLowerInvariant() -ne $originalDeviceHash){throw 'Device ordinary backup mismatch'}
$switch=LocationPage 'before';if($switch.checked -ne 'true' -or $switch.enabled -ne 'true' -or $switch.clickable -ne 'true'){throw 'Enabled observed Use location switch required'}
@{run=$run;device=$Device;api=28;providers=$providersBefore;nativeSwitchChecked=$true;permissions=$before;deviceOrdinarySha256=$originalDeviceHash;hostOrdinarySha256=$originalHostHash}|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $folder ($name+'-before.json')) -Encoding utf8
$native=$null;$passed=$false;$result=$null;$nativeExit=$null;$failure=$null;$cleanupFailure=$null;$changed=$false;$exported=$false;$removed=$false;$restored=$false;$providersAfter=$null;$providersRestored=$null;$permissionUiObserved=$false;$focusSamples=0;$afterPermissions=$null;$deviceRestored=$false;$hostRestored=$false;$switchRestored=$false;$permissionsUnchanged=$false
Push-Location $root
try{
  $m=[regex]::Match($switch.bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$');if(-not $m.Success){throw 'Observed switch bounds required'}
  $x=[int](([int]$m.Groups[1].Value+[int]$m.Groups[3].Value)/2);$y=[int](([int]$m.Groups[2].Value+[int]$m.Groups[4].Value)/2)
  $changed=$true;Native @('shell','input','tap',"$x","$y")|Out-Null
  $off=LocationPage 'off';if($off.checked -ne 'false'){throw 'Native switch did not become off'}
  $providersOff=(Native @('shell','settings','get','secure','location_providers_allowed')).Trim()
  if($providersOff -notin @('','null')){throw 'A Location provider remains enabled'}
  CaptureSystem 'off'
  $arguments=@('test','integration_test/settings_phase07_location_off_test.dart','--no-pub','--no-uninstall','--reporter','expanded','-d',$Device,('--dart-define=SETTINGS_LOCATION_OFF_RUN='+$run))
  $native=Start-Process -FilePath 'D:/tools/flutter/bin/flutter.bat' -ArgumentList $arguments -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError $stderr -PassThru
  $deadline=[DateTime]::UtcNow.AddMinutes(7);$nextSample=[DateTime]::UtcNow
  while(-not $native.HasExited){
    if([DateTime]::UtcNow -gt $deadline){StopOwned $native;throw 'Current native runner deadline exceeded'}
    if([DateTime]::UtcNow -ge $nextSample){
      $focus=(Native @('shell','dumpsys','window')|Select-String 'mCurrentFocus').Line
      if($focus -match 'GrantPermissionsActivity'){$permissionUiObserved=$true}
      if($focus -match 'ir\.mci\.mygame\.p2e/'){$focusSamples++}
      $nextSample=[DateTime]::UtcNow.AddSeconds(1)
    }
    Start-Sleep -Milliseconds 250;$native.Refresh()
  }
  $native.WaitForExit();$nativeExit=$native.ExitCode;$native=$null
  $marker='LOCATION_OFF_RESULT_'+$run+':'
  $line=Get-Content -LiteralPath $log|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
  if($nativeExit -ne 0 -or $null -eq $line){throw 'No passing current-run native result'}
  $result=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json
  if($result.run -ne $run -or -not $result.servicesDisabledAndRetryVerified -or -not $result.manualAuthenticatedSaveAndReadBack -or -not $result.originalCallerAndSessionPreserved -or $result.captureCount -ne 3 -or $permissionUiObserved -or $focusSamples -lt 3){throw 'Native result/focus invariants failed'}
  ExportCaptures;$exported=$true
  $providersAfter=(Native @('shell','settings','get','secure','location_providers_allowed')).Trim()
  if($providersAfter -notin @('','null')){throw 'Location became enabled during native scenario'}
  $off=LocationPage 'after-test';if($off.checked -ne 'false'){throw 'Native switch unexpectedly enabled'}
  $result|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ($name+'-execution.json')) -Encoding utf8
  $passed=$true
}catch{$failure=$_.Exception.Message}
finally{
  try{
    if($null -ne $native){StopOwned $native}
    Native @('shell','am','force-stop',$package)|Out-Null
    Native @('install','-r',$deviceOrdinary)|Out-Null
    Copy-Item -LiteralPath $hostOrdinary -Destination $hostApk -Force
    $deviceRestored=((Native @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant() -eq $originalDeviceHash
    $hostRestored=(Get-FileHash -LiteralPath $hostApk).Hash.ToLowerInvariant() -eq $originalHostHash
    if(-not $deviceRestored -or -not $hostRestored){throw 'Separate device/host ordinary restoration mismatch'}
    RemoveOwnedCaptures;$removed=$true
    if($changed){
      # Android9's global enable operation can expand the provider set. Restore
      # only the exact captured GPS allowlist, never permissions or AppOps.
      Native @('shell','settings','put','secure','location_providers_allowed',('+'+$providersBefore))|Out-Null
    }
    $providersRestored=(Native @('shell','settings','get','secure','location_providers_allowed')).Trim()
    $on=LocationPage 'restored'
    $switchRestored=$providersRestored -ceq $providersBefore -and $on.checked -eq 'true'
    if(-not $switchRestored){throw 'Original provider list/native switch not restored'}
    CaptureSystem 'restored'
    $afterPermissions=PermissionSnapshot
    foreach($permission in $before.Keys){if($before[$permission].granted -ne $afterPermissions[$permission].granted -or $before[$permission].flags -ne $afterPermissions[$permission].flags){throw 'Permission grants/flags changed'}}
    $permissionsUnchanged=$true
    Native @('shell','rm','-f',$remoteXml)|Out-Null
    $restored=$true
  }catch{$cleanupFailure=$_.Exception.Message}
  $overall=$passed -and $restored -and $removed -and $exported -and $null -eq $failure -and $null -eq $cleanupFailure
  @{run=$run;device=$Device;api=28;runnerPassed=$overall;nativeExit=$nativeExit;execution=$result;nativeScenarioPassed=$passed;providersBefore=$providersBefore;providersAfterTest=$providersAfter;providersRestored=$providersRestored;nativeSwitchRestored=$switchRestored;permissionBefore=$before;permissionAfter=$afterPermissions;permissionsUnchanged=$permissionsUnchanged;permissionUiObserved=$permissionUiObserved;ownedAppFocusSamples=$focusSamples;deviceOrdinaryRestored=$deviceRestored;hostOrdinaryRestored=$hostRestored;deviceOrdinarySha256=$originalDeviceHash;hostOrdinarySha256=$originalHostHash;ownedCapturesRemoved=$removed;capturesExported=$exported;applicationDataCleared=$false;permissionGrantCommand='NONE';testProviderAdded=$false;appOpsChanged=$false;productionProviderVerified=$false;iosVerified=$false;finalVisualAccepted=$false;phaseGate='IN_PROGRESS';failure=$failure;cleanupFailure=$cleanupFailure}|ConvertTo-Json -Depth 9|Set-Content -LiteralPath (Join-Path $folder ($name+'-verdict.json')) -Encoding utf8
  Pop-Location
}
if(-not $overall){throw ('Legacy services-off verification incomplete: '+$failure+'; restoration: '+$cleanupFailure)}
'Actual API28 services-off/Retry/Manual HTTP Save passed; provider/switch, permissions, host/device ordinary APKs and exact capture cleanup verified.'
