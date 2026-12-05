param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5556')
# D-308 / PE-016: observed native Allow on a fresh, named API28 fixture only.
$ErrorActionPreference='Stop'
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$name='phase07-legacy-allow'
$nativeLog=Join-Path $evidence ($name+'-native.log')
$errorLog=Join-Path $evidence ($name+'-stderr.log')
$observerPath=Join-Path $evidence ($name+'-observer.json')
$ordinary=Join-Path $projectRoot ('build/product-verification/'+$name+'-original.apk')
$runId=[guid]::NewGuid().ToString('N')
function AdbChecked([string[]]$Arguments){
  $out=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android fixture command failed: '+($Arguments-join ' '))}
  return $out
}
function InstalledPath {
  $path=((AdbChecked @('shell','pm','path',$package))-replace '^package:','').Trim()
  if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
  return $path
}
function PermissionSnapshot {
  $dump=(AdbChecked @('shell','dumpsys','package',$package))-join "`n"
  if([regex]::Matches($dump,'(?m)^\s+User \d+:.*installed=true').Count -ne 1 -or $dump -notmatch 'runtime permissions:'){throw 'Single installed-user runtime metadata required.'}
  $result=@{}
  foreach($permission in @('WRITE_EXTERNAL_STORAGE','READ_EXTERNAL_STORAGE','ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
    if($dump -notmatch ('(?m)^\s+android\.permission\.'+$permission+'\s*$')){throw 'Requested manifest permission missing.'}
    # D-306: API28 omits zero flags; preserve explicit grant=true.
    $records=[regex]::Matches($dump,('(?m)^[ \t]+android\.permission\.'+$permission+': granted=(true|false)(?:, flags=\[([^\]\r\n]*)\])?[ \t]*\r?$'))
    if($records.Count -gt 1){throw 'Ambiguous permission record.'}
    if($records.Count -eq 1){
      $flags=@($records[0].Groups[2].Value-split '[|\s]+'|Where-Object {$_}|Sort-Object)
      if(@($flags|Where-Object {$_ -notin @('USER_SET','USER_FIXED')}).Count){throw 'Unknown/fixed permission flags; fixture refused.'}
      $result[$permission]=@{granted=($records[0].Groups[1].Value -eq 'true');flags=($flags-join '|')}
    }elseif($dump -match ('(?m)^\s+android\.permission\.'+$permission+':')){throw 'Malformed permission record.'}
    else{$result[$permission]=@{granted=$false;flags=''}}
  }
  return $result
}
function AppEntries([string]$folder='.'){
  return @(((AdbChecked @('shell','run-as',$package,'ls','-A',$folder))-join "`n")-split '\s+'|Where-Object {$_})
}
function AssertDisposableData {
  $items=AppEntries
  if(@($items|Where-Object {$_ -notin @('app_flutter','cache','code_cache','files')}).Count){throw 'Configured app data; fixture/reset refused.'}
  if($items -contains 'files' -and @((AppEntries 'files')|Where-Object {$_ -ne 'profileInstalled'}).Count){throw 'User/credential/financial files; reset refused.'}
  if($items -contains 'app_flutter' -and @((AppEntries 'app_flutter')|Where-Object {$_ -ne 'flutter_assets' -and $_ -notmatch '^res_timestamp-\d+-\d+$'}).Count){throw 'Unknown Flutter data; reset refused.'}
  foreach($folder in @('cache','code_cache')){if($items -contains $folder -and (AppEntries $folder).Count){throw 'Nonempty cache; reset refused.'}}
  return $items
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim() -ne '28' -or (AdbChecked @('shell','am','get-current-user')).Trim() -ne '0' -or (AdbChecked @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_settings_api28'){throw 'Named owned API28/user0 emulator required.'}
if((AdbChecked @('shell','settings','get','secure','location_mode')).Trim() -eq '0'){throw 'Location services must already be enabled; no setting is changed.'}
$before=PermissionSnapshot
foreach($state in $before.Values){if($state.granted -or $state.flags){throw 'Existing grant/choice; fixture refused.'}}
$beforeData=AssertDisposableData
$originalHash=((AdbChecked @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
$known=Get-Content (Join-Path $projectRoot 'docs/reports/setting/evidence/phase-02/phase02-native-cleanup-verdict.json') -Raw|ConvertFrom-Json
if(-not $known.runnerPassed -or $originalHash -ne $known.restoredApkSha256){throw 'Installed APK must match the verified ordinary build.'}
AdbChecked @('pull',(InstalledPath),$ordinary)|Out-Null
if((Get-FileHash $ordinary).Hash.ToLowerInvariant() -ne $originalHash){throw 'Original backup hash mismatch.'}
[ordered]@{runId=$runId;device=$Device;api=28;permissions=$before;data=$beforeData;originalApkSha256=$originalHash}|ConvertTo-Json -Depth 6|Set-Content (Join-Path $evidence ($name+'-before.json')) -Encoding utf8
$driver=$null;$native=$null;$nativeExit=$null;$passed=$false;$result=$null;$reset=$false;$cleanupFailure=$null;$ordinaryRestored=$false;$restoredHash=$null;$afterTest=$null;$restored=$null;$choices=$null
Push-Location $projectRoot
try {
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$observerPath,$evidence,$name,$runId -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$outputPath,$folder,$prefix,$nonce)
    $ErrorActionPreference='Stop';$events=@();$samples=@();$point=$false
    function Native([string[]]$Arguments){$out=& $testAdb -s $testDevice @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Native command failed: '+($Arguments-join ' ')+'; '+($out-join ' '))};return $out}
    function HasMarker([string]$text){return (Test-Path $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch $text -Quiet)}
    try {
      $deadline=[DateTime]::UtcNow.AddMinutes(4);$chosen=$false
      while([DateTime]::UtcNow -lt $deadline){
        if(HasMarker ('LOCATION_LEGACY_REQUEST_'+$nonce)){
          $focus=(Native @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
          if($focus -match 'com\.(google\.android|android)\.packageinstaller/.*GrantPermissionsActivity'){
            $xmlPath=Join-Path $folder ($prefix+'-allow.xml')
            $dumped=$false;$dumpAttempts=@()
            for($attempt=0;$attempt -lt 3;$attempt++){
              $dumpOutput=(Native @('shell','uiautomator','dump','/data/local/tmp/mygame-legacy-location.xml'))-join "`n"
              $dumpAttempts+=$dumpOutput
              if($dumpOutput -match 'UI hierchary dumped to: /data/local/tmp/mygame-legacy-location.xml'){$dumped=$true;break}
              Start-Sleep -Milliseconds 300
            }
            $dumpAttempts|Set-Content (Join-Path $folder ($prefix+'-ui-dump.log')) -Encoding utf8
            if(-not $dumped){throw 'Native hierarchy observation did not produce its XML; no input performed.'}
            Native @('pull','/data/local/tmp/mygame-legacy-location.xml',$xmlPath)|Out-Null
            $raw=Get-Content -LiteralPath $xmlPath -Raw -Encoding utf8
            if($raw -notmatch '(?i)MyGame' -or $raw -notmatch '(?i)location'){throw 'Observed prompt must identify MyGame and Location.'}
            [xml]$tree=$raw
            $nodes=@($tree.SelectNodes('//node')|Where-Object {$_.'resource-id' -match ':id/permission_allow_button$' -and $_.text -eq 'ALLOW' -and $_.enabled -eq 'true' -and $_.clickable -eq 'true' -and $_.package -match '^com\.(google\.android|android)\.packageinstaller$'})
            if($nodes.Count -ne 1){throw 'One exact observed native ALLOW control required.'}
            $bounds=[regex]::Match($nodes[0].bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
            if(-not $bounds.Success){throw 'Observed bounds unavailable.'}
            Native @('shell','screencap','-p','/data/local/tmp/mygame-legacy-location.png')|Out-Null
            Native @('pull','/data/local/tmp/mygame-legacy-location.png',(Join-Path $folder ($prefix+'-allow.png')))|Out-Null
            Native @('emu','geo','fix','51.395','35.756')|Out-Null
            $focus=(Native @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
            if($focus -notmatch 'com\.(google\.android|android)\.packageinstaller/.*GrantPermissionsActivity'){throw 'Permission focus changed before input.'}
            $x=[int](([int]$bounds.Groups[1].Value+[int]$bounds.Groups[3].Value)/2)
            $y=[int](([int]$bounds.Groups[2].Value+[int]$bounds.Groups[4].Value)/2)
            Native @('shell','input','tap',"$x","$y")|Out-Null
            $events+=@{action='ALLOW';observedPackage=$nodes[0].package;resourceId=$nodes[0].'resource-id';bounds=$nodes[0].bounds}
            $chosen=$true;break
          }
        }
        Start-Sleep -Milliseconds 200
      }
      if(-not $chosen){throw 'No current-run native Location Allow observed.'}
      $deadline=[DateTime]::UtcNow.AddSeconds(75)
      while([DateTime]::UtcNow -lt $deadline){
        Native @('emu','geo','fix','51.395','35.756')|Out-Null
        $dump=(Native @('shell','dumpsys','package','ir.mci.mygame.p2e'))-join "`n"
        $coarse=$dump -match 'ACCESS_COARSE_LOCATION: granted=true'
        $fine=$dump -match 'ACCESS_FINE_LOCATION: granted=true'
        $samples+=@{coarse=$coarse;fine=$fine}
        if(HasMarker ('LOCATION_LEGACY_POINT_CONFIRMED_'+$nonce)){$point=$true;break}
        Start-Sleep -Milliseconds 500
      }
      if(-not $point -or @($samples|Where-Object {$_.coarse -and $_.fine}).Count -eq 0){throw 'No native Me under actual legacy grants.'}
      @{runId=$nonce;allObserved=$true;events=$events;pointConfirmed=$point;samples=$samples;permissionGrantCommand='NONE';locationFix='public emulator fixture; not a geocoder'}|ConvertTo-Json -Depth 6|Set-Content $outputPath -Encoding utf8
    } catch {
      @{runId=$nonce;allObserved=$false;events=$events;samples=$samples;error=$_.Exception.Message}|ConvertTo-Json -Depth 6|Set-Content $outputPath -Encoding utf8
    } finally {
      Native @('shell','rm','-f','/data/local/tmp/mygame-legacy-location.xml','/data/local/tmp/mygame-legacy-location.png')|Out-Null
    }
  }
  $flutter=(Get-Command flutter -ErrorAction Stop).Source
  $arguments=@('test','integration_test/settings_phase07_permission_approx_test.dart','-d',$Device,'--no-pub','--no-uninstall','--reporter','expanded','--dart-define=SETTINGS_PERMISSION_LEGACY_ALLOW=true',('--dart-define=SETTINGS_PERMISSION_APPROX_RUN='+$runId))
  $native=Start-Process -FilePath $flutter -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -RedirectStandardOutput $nativeLog -RedirectStandardError $errorLog -PassThru
  $deadline=[DateTime]::UtcNow.AddMinutes(7)
  while(-not $native.HasExited){
    $observer=if(Test-Path $observerPath){Get-Content $observerPath -Raw|ConvertFrom-Json}else{$null}
    if([DateTime]::UtcNow -gt $deadline -or ($null -ne $observer -and $observer.runId -eq $runId -and -not $observer.allObserved)){
      $owned=Get-CimInstance Win32_Process -Filter ('ProcessId='+$native.Id)
      if($null -eq $owned -or $owned.CommandLine -notlike ('*SETTINGS_PERMISSION_APPROX_RUN='+$runId+'*')){throw 'Owned process identity changed; termination refused.'}
      $native.Kill($true);break
    }
    Start-Sleep -Milliseconds 250;$native.Refresh()
  }
  $native.WaitForExit();$nativeExit=$native.ExitCode
  if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5|Out-Null}
  $choices=if(Test-Path $observerPath){Get-Content $observerPath -Raw|ConvertFrom-Json}else{$null}
  $marker='LOCATION_LEGACY_RESULT_'+$runId+':'
  $line=Get-Content $nativeLog|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
  if($null -ne $line){$result=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json}
  $passed=$nativeExit -eq 0 -and $null -ne $choices -and $choices.runId -eq $runId -and $choices.allObserved -and $null -ne $result -and $result.nativeMeVisible -and $result.detailsSaveReadBackVerified -and $result.originalCallerRestored -and $result.accountAndSessionPreserved
} finally {
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction SilentlyContinue|Out-Null;Remove-Job $driver}
  try {
    AdbChecked @('shell','am','force-stop',$package)|Out-Null
    AdbChecked @('install','-r',$ordinary)|Out-Null
    Copy-Item $ordinary (Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk') -Force
    $restoredHash=((AdbChecked @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
    if($restoredHash -ne $originalHash){throw 'Original APK restoration mismatch.'}
    $ordinaryRestored=$true
    $afterTest=PermissionSnapshot
    foreach($permission in @('WRITE_EXTERNAL_STORAGE','READ_EXTERNAL_STORAGE')){if($afterTest[$permission].granted -ne $before[$permission].granted -or $afterTest[$permission].flags -ne $before[$permission].flags){throw 'Unrelated storage permission changed; reset refused.'}}
    $afterData=AssertDisposableData
    # Only this empty test package's observed Location grant/USER_SET is reset.
    AdbChecked @('uninstall',$package)|Out-Null
    AdbChecked @('install',$ordinary)|Out-Null
    $reset=$true;$restored=PermissionSnapshot
    foreach($permission in $before.Keys){if($restored[$permission].granted -ne $before[$permission].granted -or $restored[$permission].flags -ne $before[$permission].flags){throw 'Original permissions/flags not restored.'}}
    $restoredHash=((AdbChecked @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
    if($restoredHash -ne $originalHash){throw 'Final ordinary APK hash mismatch.'}
    AssertDisposableData|Out-Null
  }catch{$cleanupFailure=$_.Exception.Message}
  [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;device=$Device;api=28;nativeExitCode=$nativeExit;nativeScenarioPassed=$passed;runnerPassed=($passed -and $reset -and $null -eq $cleanupFailure);cleanupFailure=$cleanupFailure;nativeResult=$result;observer=$choices;before=$before;afterTest=$afterTest;restored=$restored;fixturePackageReset=$reset;originalApkSha256=$originalHash;restoredApkSha256=$restoredHash;integrationHostRetained=(-not $ordinaryRestored);permissionGrantCommand='NONE';systemLocationSwitchChanged=$false;productionProviderVerified=$false;iosVerified=$false;finalVisualAccepted=$false;phaseStatus='IN_PROGRESS'}|ConvertTo-Json -Depth 9|Set-Content (Join-Path $evidence ($name+'-verdict.json')) -Encoding utf8
  Pop-Location
}
if($null -ne $cleanupFailure){throw ('Fixture cleanup failed: '+$cleanupFailure)}
if(-not $passed){throw 'Actual legacy Location Allow did not pass; inspect retained evidence.'}
'Actual API28 Allow, Me, server-selected Details Save and caller return passed; original APK and permission state restored.'
