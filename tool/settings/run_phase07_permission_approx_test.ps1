param([string]$Device='emulator-5554')
# D-295: native Android test fixture, not Windows UI automation or a product path.
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$name='phase07-permission-approx'
$nativeLog=Join-Path $evidence ($name+'-native.log')
$driverPath=Join-Path $evidence ($name+'-driver.json')
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot ('build/product-verification/'+$name+'-ordinary.apk')
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android fixture command failed: '+($Arguments -join ' '))}
  return $output
}
function PermissionSnapshot {
  for($attempt=0;$attempt -lt 40;$attempt++){
    $dump=(AdbChecked @('shell','dumpsys','package',$package)) -join "`n"
    $result=@{}
    foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
      $match=[regex]::Match($dump,('android\.permission\.'+$permission+':\s*granted=(true|false),\s*flags=\[([^\]]*)\]'))
      if(-not $match.Success){break}
      $result[$permission]=[ordered]@{granted=$match.Groups[1].Value -eq 'true';flags=(($match.Groups[2].Value -split '\|' | ForEach-Object {$_.Trim()} | Where-Object {$_} | Sort-Object) -join '|')}
    }
    if($result.Count -eq 2){return $result}
    Start-Sleep -Milliseconds 250
  }
  throw 'Runtime permission metadata unavailable.'
}
function AssertDisposableData {
  $rootItems=((AdbChecked @('shell','run-as',$package,'ls','-A')) -join "`n") -split '\s+' | Where-Object {$_}
  if(@($rootItems | Where-Object {$_ -notin @('app_flutter','cache','code_cache','files')}).Count){throw 'Configured app data; refusing test-package reset.'}
  $files=((AdbChecked @('shell','run-as',$package,'ls','-A','files')) -join "`n") -split '\s+' | Where-Object {$_}
  if(@($files | Where-Object {$_ -ne 'profileInstalled'}).Count){throw 'User files present; refusing reset.'}
  $assets=((AdbChecked @('shell','run-as',$package,'ls','-A','app_flutter')) -join "`n") -split '\s+' | Where-Object {$_}
  if(@($assets | Where-Object {$_ -ne 'flutter_assets' -and $_ -notmatch '^res_timestamp-\d+-\d+$'}).Count){throw 'Unexpected Flutter data; refusing reset.'}
  foreach($directory in @('cache','code_cache')){
    $contents=((AdbChecked @('shell','run-as',$package,'ls','-A',$directory)) -join "`n").Trim()
    if($contents){throw 'Nonempty app cache; refusing destructive fixture cleanup.'}
  }
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Physical devices are refused.'}
Push-Location $projectRoot
$before=$null;$driver=$null;$prepared=$false;$passed=$false
$runId=[guid]::NewGuid().ToString('N')
try{
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence ($name+'-product-build.log')) 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  AdbChecked @('install','-r',$ordinary) | Out-Null
  $before=PermissionSnapshot
  foreach($entry in $before.Values){
    if($entry.granted -or $entry.flags -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED'){throw 'Existing permission choices must remain untouched; fresh unconfigured emulator required.'}
  }
  if((AdbChecked @('shell','cmd','location','is-location-enabled')).Trim() -ne 'true'){throw 'Location services must already be enabled; this runner does not change them.'}
  $before | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $evidence ($name+'-before.json')) -Encoding utf8
  $prepared=$true
  # No pre-grant, AppOps, Chrome or service toggle. The public GPS fixture follows
  # the actual observed Approximate Allow; only its created access is revoked.
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$driverPath,$evidence,$name,$runId -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$verdictPath,$evidenceDir,$evidenceName,$run)
    $ErrorActionPreference='Stop'; $events=@(); $armed=$false; $samples=@()
    function Native([string[]]$Arguments){
      $out=& $testAdb -s $testDevice @Arguments 2>&1
      if($LASTEXITCODE -ne 0){throw ('Native test command failed: '+($Arguments -join ' '))}
      return $out
    }
    function Observe([string]$stage){
      $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
      if($focus -notmatch 'permissioncontroller.*GrantPermissionsActivity'){throw 'Expected native Location permission Activity'}
      $remote='/data/local/tmp/mygame-location-approx.xml'
      $path=Join-Path $evidenceDir ($evidenceName+'-'+$stage+'.xml')
      Native @('shell','uiautomator','dump',$remote) | Out-Null
      Native @('pull',$remote,$path) | Out-Null
      $raw=Get-Content -LiteralPath $path -Raw -Encoding utf8
      if($raw -notmatch '(?i)MyGame' -or $raw -notmatch '(?i)location'){throw 'Permission prompt must identify this test app and Location'}
      return [xml]$raw
    }
    function Control($tree,[string]$suffix,[string]$label){
      $nodes=@($tree.SelectNodes('//node') | Where-Object {
        $_.package -match '^com\.(google\.android|android)\.permissioncontroller$' -and
        $_.GetAttribute('resource-id').EndsWith(':id/'+$suffix) -and
        $_.enabled -eq 'true' -and $_.clickable -eq 'true'
      })
      if($nodes.Count -ne 1 -or $nodes[0].GetAttribute('text') -ne $label){throw 'One exact observed native control required'}
      return $nodes[0]
    }
    function Tap($node){
      $b=[regex]::Match($node.GetAttribute('bounds'),'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
      if(-not $b.Success){throw 'Missing observed bounds'}
      $x=[int](([int]$b.Groups[1].Value+[int]$b.Groups[3].Value)/2)
      $y=[int](([int]$b.Groups[2].Value+[int]$b.Groups[4].Value)/2)
      $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
      if($focus -notmatch 'permissioncontroller.*GrantPermissionsActivity'){throw 'Permission target changed before input'}
      Native @('shell','input','tap',"$x","$y") | Out-Null
    }
    try{
      $deadline=[DateTime]::UtcNow.AddMinutes(3); $observed=$false
      while([DateTime]::UtcNow -lt $deadline){
        if((Test-Path $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch ('LOCATION_APPROX_REQUEST_'+$run) -Quiet)){
          $armed=$true
          $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
          if($focus -match 'permissioncontroller.*GrantPermissionsActivity'){$observed=$true;break}
        }
        Start-Sleep -Milliseconds 250
      }
      if(-not $observed){throw 'No native request bound to this run'}
      $tree=Observe 'before-selection'
      $coarse=Control $tree 'permission_location_accuracy_radio_coarse' 'Approximate'
      Tap $coarse
      $events+=@{action='SELECT_APPROXIMATE';resource=$coarse.GetAttribute('resource-id')}
      @{runId=$run;events=$events;allObserved=$false;stage='accuracy_selected'} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
      $tree=Observe 'selected-approximate'
      $coarse=Control $tree 'permission_location_accuracy_radio_coarse' 'Approximate'
      if($coarse.GetAttribute('checked') -ne 'true'){throw 'Approximate radio not actually selected'}
      $allow=Control $tree 'permission_allow_foreground_only_button' 'While using the app'
      $remotePng='/data/local/tmp/mygame-location-approx.png'
      Native @('shell','screencap','-p',$remotePng) | Out-Null
      Native @('pull',$remotePng,(Join-Path $evidenceDir ($evidenceName+'-selected-approximate.png'))) | Out-Null
      # Populate the emulator hardware's public fix before the OS starts a
      # coarse low-power GPS request. This does not grant app access; it avoids
      # beginning with the emulator's old hardware fix and waiting a10min cycle.
      Native @('emu','geo','fix','51.395','35.756') | Out-Null
      Tap $allow
      $events+=@{action='ALLOW_WHILE_USING';resource=$allow.GetAttribute('resource-id')}
      @{runId=$run;events=$events;allObserved=$false;stage='foreground_allow_selected'} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
      $deadline=[DateTime]::UtcNow.AddSeconds(90); $point=$false
      while([DateTime]::UtcNow -lt $deadline){
        # Public development fixture only. Android owns coarse reduction.
        Native @('emu','geo','fix','51.395','35.756') | Out-Null
        $dump=(Native @('shell','dumpsys','package','ir.mci.mygame.p2e')) -join "`n"
        $c=[regex]::Match($dump,'ACCESS_COARSE_LOCATION: granted=(true|false)')
        $f=[regex]::Match($dump,'ACCESS_FINE_LOCATION: granted=(true|false)')
        if($c.Success -and $f.Success){
          $sample=@{coarse=$c.Groups[1].Value -eq 'true';fine=$f.Groups[1].Value -eq 'true'}
          $samples+=$sample
          if($sample.fine){throw 'Unexpected Fine grant after Approximate choice'}
          if(@($samples | Where-Object {$_.coarse -and -not $_.fine}).Count -eq 1){
            @{runId=$run;events=$events;allObserved=$false;stage='coarse_only_observed';samples=$samples} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
          }
        }
        if(Select-String -LiteralPath $testLog -SimpleMatch ('LOCATION_APPROX_POINT_CONFIRMED_'+$run) -Quiet){$point=$true;break}
        Start-Sleep -Milliseconds 750
      }
      if(-not $point -or @($samples | Where-Object {$_.coarse -and -not $_.fine}).Count -eq 0){throw 'No actual point under observed Coarse-only access'}
      @{runId=$run;events=$events;allObserved=$true;pointConfirmed=$point;coarseOnlySamples=@($samples | Where-Object {$_.coarse -and -not $_.fine}).Count;fineGrantedSamples=@($samples | Where-Object {$_.fine}).Count;locationFix='public emulator fixture seeded before native Allow and repeated afterward; no personal fix';permissionGrantCommand='NONE'} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
      Native @('shell','rm','-f','/data/local/tmp/mygame-location-approx.xml',$remotePng) | Out-Null
    }catch{
      @{runId=$run;events=$events;allObserved=$false;error=$_.Exception.Message;samples=$samples} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
      if($armed){Native @('shell','am','force-stop','ir.mci.mygame.p2e') | Out-Null}
      throw
    }
  }
  & flutter test integration_test/settings_phase07_permission_approx_test.dart -d $Device --no-pub --reporter expanded "--dart-define=SETTINGS_PERMISSION_APPROX_RUN=$runId" > $nativeLog 2>&1
  $passed=$LASTEXITCODE -eq 0
  if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5 | Out-Null}
  $choices=if(Test-Path $driverPath){Get-Content $driverPath -Raw | ConvertFrom-Json}else{$null}
  $passed=$passed -and $null -ne $choices -and $choices.runId -eq $runId -and $choices.allObserved -and $choices.events.Count -eq 2
}finally{
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction SilentlyContinue | Out-Null;Remove-Job $driver}
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    AdbChecked @('install','-r',$ordinary) | Out-Null
    $afterTest=PermissionSnapshot
    if($afterTest['ACCESS_FINE_LOCATION'].granted){$passed=$false}
    foreach($permission in @('ACCESS_FINE_LOCATION','ACCESS_COARSE_LOCATION')){
      if($afterTest[$permission].granted){AdbChecked @('shell','pm','revoke',$package,('android.permission.'+$permission)) | Out-Null}
    }
    $afterRevoke=PermissionSnapshot
    $needsPackageReset=$false
    foreach($permission in $before.Keys){
      $unownedFlags=(($afterRevoke[$permission].flags -split '\|' | Where-Object {$_ -notin @('USER_SET','USER_FIXED')} | Sort-Object) -join '|')
      if($unownedFlags -ne $before[$permission].flags){
        $withoutAccuracy=(($unownedFlags -split '\|' | Where-Object {$_ -ne '524288'} | Sort-Object) -join '|')
        if($permission -ne 'ACCESS_COARSE_LOCATION' -or $withoutAccuracy -ne $before[$permission].flags){throw 'Unrelated permission flags changed; refusing to overwrite them.'}
        $needsPackageReset=$true
      }
      # Only clear choices created by this fresh test; never a pre-existing choice.
      AdbChecked @('shell','pm','clear-permission-flags',$package,('android.permission.'+$permission),'user-set','user-fixed') | Out-Null
    }
    if($needsPackageReset){
      # D-296: no supported pm flag reset exists for selected accuracy. Only
      # verified empty/disposable test data permits standard package reinstall.
      AssertDisposableData
      AdbChecked @('uninstall',$package) | Out-Null
      AdbChecked @('install',$ordinary) | Out-Null
    }
    $restored=PermissionSnapshot
    foreach($permission in $before.Keys){
      if($restored[$permission].granted -ne $before[$permission].granted -or $restored[$permission].flags -ne $before[$permission].flags){throw 'Runtime permission restoration mismatch.'}
    }
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((AdbChecked @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
    $hostHash=(Get-FileHash $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK hash mismatch.'}
    $recordedDriver=if(Test-Path $driverPath){Get-Content $driverPath -Raw | ConvertFrom-Json}else{$null}
    $recordedChoices=if($null -ne $recordedDriver -and $recordedDriver.runId -eq $runId){@($recordedDriver.events).Count}else{0}
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');nativeScenarioPassed=$passed;before=$before;afterTest=$afterTest;restored=$restored;permissionRestorationPassed=$true;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;foregroundStartedAfterRestore=$false;expectedPermissionChoices='observed Approximate radio then While using; public GPS fixture; no Fine grant';recordedActionCount=$recordedChoices;fixture='owned unconfigured Android emulator only';phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 7 | Set-Content (Join-Path $evidence ($name+'-verdict.json')) -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native Approximate Allow verification failed; inspect retained evidence.'}
'Actual Approximate Allow, Me and Details/HTTP return passed; original permissions/flags/APK restored.'

