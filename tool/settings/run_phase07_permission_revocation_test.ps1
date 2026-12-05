param([string]$Device='emulator-5554')
# D-301: owned Android Settings revocation, never Windows privacy automation.
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe';$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$name='phase07-permission-revocation'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot ('build/product-verification/'+$name+'-ordinary.apk')
$testBinary=Join-Path $projectRoot ('build/product-verification/'+$name+'-test.apk')
$runId=[guid]::NewGuid().ToString('N')
function Native([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Native fixture command failed: '+($Arguments -join ' '))}
  return $output
}
function Permissions {
  for($attempt=0;$attempt -lt 40;$attempt++){
    $dump=(Native @('shell','dumpsys','package',$package)) -join "`n";$result=@{}
    foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
      $m=[regex]::Match($dump,('android\.permission\.'+$permission+':\s*granted=(true|false),\s*flags=\[([^\]]*)\]'))
      if(-not $m.Success){break}
      $result[$permission]=[ordered]@{granted=$m.Groups[1].Value -eq 'true';flags=(($m.Groups[2].Value -split '\|' | ForEach-Object {$_.Trim()} | Where-Object {$_} | Sort-Object) -join '|')}
    }
    if($result.Count -eq 2){return $result}
    Start-Sleep -Milliseconds 250
  }
  throw 'Permission metadata unavailable.'
}
if((Native @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Physical devices refused.'}
Push-Location $projectRoot
$prepared=$false;$before=$null;$driver=$null;$passed=$false;$first=$null;$second=$null;$beforeExit=$null
try{
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence ($name+'-product-build.log')) 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  Native @('install','-r',$ordinary) | Out-Null
  $before=Permissions
  foreach($entry in $before.Values){if($entry.granted -or $entry.flags -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED'){throw 'Fresh unconfigured permissions required; existing choices preserved.'}}
  if((Native @('shell','cmd','location','is-location-enabled')).Trim() -ne 'true'){throw 'Location must already be enabled.'}
  $before | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $evidence ($name+'-before.json')) -Encoding utf8
  $prepared=$true
  foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){Native @('shell','pm','grant',$package,('android.permission.'+$permission)) | Out-Null}
  foreach($stage in @('before','after')){
    $log=Join-Path $evidence ($name+'-'+$stage+'-native.log')
    $receipt=Join-Path $evidence ($name+'-'+$stage+'-driver.json')
    Set-Content -LiteralPath $log -Value '' -Encoding utf8
    $priorTestApk=if($stage -eq 'after'){$first.testApkSha256}else{''}
    $driver=Start-Job -ArgumentList $adb,$Device,$log,$receipt,$evidence,$runId,$stage,$priorTestApk -ScriptBlock {
      param($testAdb,$testDevice,$testLog,$receiptPath,$folder,$nonce,$phase,$priorApk)
      $ErrorActionPreference='Stop';$armed=$false
      function Native([string[]]$Arguments){$out=& $testAdb -s $testDevice @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Native observer command failed: '+($Arguments -join ' '))};return $out}
      function Dump([string]$suffix){
        $remote='/data/local/tmp/mygame-revocation.xml';$local=Join-Path $folder ('phase07-permission-revocation-'+$suffix+'.xml')
        Native @('shell','uiautomator','dump',$remote) | Out-Null;Native @('pull',$remote,$local) | Out-Null
        return [xml](Get-Content -LiteralPath $local -Raw -Encoding utf8)
      }
      function TapNode($node){
        while($node -and $node.clickable -ne 'true'){$node=$node.ParentNode}
        if(-not $node -or $node.enabled -ne 'true' -or $node.package -notmatch '^(com\.android\.settings|com\.(google\.)?android\.permissioncontroller)$'){throw 'One enabled observed native Settings control required.'}
        $m=[regex]::Match($node.bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
        if(-not $m.Success){throw 'Observed native bounds required.'}
        $x=[int](([int]$m.Groups[1].Value+[int]$m.Groups[3].Value)/2);$y=[int](([int]$m.Groups[2].Value+[int]$m.Groups[4].Value)/2)
        Native @('shell','input','tap',"$x","$y") | Out-Null
      }
      function Image([string]$suffix){Native @('shell','screencap','-p','/data/local/tmp/mygame-revocation.png') | Out-Null;Native @('pull','/data/local/tmp/mygame-revocation.png',(Join-Path $folder ('phase07-permission-revocation-'+$suffix+'.png'))) | Out-Null}
      function Denied {
        $dump=(Native @('shell','dumpsys','package','ir.mci.mygame.p2e')) -join "`n"
        return $dump -match 'ACCESS_COARSE_LOCATION:\s*granted=false' -and $dump -match 'ACCESS_FINE_LOCATION:\s*granted=false'
      }
      function TestApkHash {
        $path=((Native @('shell','pm','path','ir.mci.mygame.p2e') | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
        if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected test APK path.'}
        return ((Native @('shell','sha256sum',$path)) -split '\s+')[0].ToLowerInvariant()
      }
      try{
        $deadline=[DateTime]::UtcNow.AddMinutes(4)
        $marker=if($phase -eq 'before'){'LOCATION_REVOCATION_ME_READY_'+$nonce}else{'LOCATION_REVOCATION_AFTER_READY_'+$nonce}
        while(-not ((Test-Path -LiteralPath $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch $marker -Quiet))){
          if([DateTime]::UtcNow -gt $deadline){throw 'Current native checkpoint not reached.'}
          if($phase -eq 'before'){Native @('emu','geo','fix','51.395','35.756') | Out-Null}
          Start-Sleep -Milliseconds 500
        }
        $armed=$true
        $process=(Native @('shell','pidof','ir.mci.mygame.p2e') -join '').Trim()
        if($process -notmatch '^\d+$'){throw 'One current owned application PID required.'}
        $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
        if($focus -notmatch 'ir\.mci\.mygame\.p2e/'){throw 'Owned Map must be foreground before Settings or acknowledgement.'}
        Image ($phase+'-map')
        if($phase -eq 'before'){
          Native @('shell','am','start','-a','android.settings.APPLICATION_DETAILS_SETTINGS','-d','package:ir.mci.mygame.p2e') | Out-Null
          # The public Settings intent can restore the task's existing child
          # page. Observe each current page instead of assuming App info is top.
          $locationPage=$false
          for($step=0;$step -lt 4;$step++){
            $ui=Dump ('navigation-'+$step)
            if(-not $ui.SelectSingleNode('//node[@text="MyGame P2E"]')){throw 'Current Settings page must identify test application.'}
            if($ui.SelectSingleNode('//node[@text="Location access for this app"]')){$locationPage=$true;break}
            $permissionsNode=$ui.SelectSingleNode('//node[@text="Permissions"]')
            $locationNode=$ui.SelectSingleNode('//node[@text="Location"]')
            if($permissionsNode){TapNode $permissionsNode}elseif($locationNode){TapNode $locationNode}else{throw 'No current observed path to owned Location settings.'}
          }
          if(-not $locationPage){throw 'Observed Location settings page not reached.'}
          $radios=@($ui.SelectNodes('//node') | Where-Object {$_.'resource-id' -match ':id/deny_radio_button$'})
          if($radios.Count -ne 1 -or $radios[0].checked -ne 'false'){throw 'Granted Location must have an unchecked native deny radio.'}
          Image 'location-before'
          TapNode $radios[0]
          $deadline=[DateTime]::UtcNow.AddSeconds(12);$killed=$false
          while([DateTime]::UtcNow -lt $deadline){
            $current=(& $testAdb -s $testDevice shell pidof ir.mci.mygame.p2e 2>$null) -join ' '
            if($current -notmatch ('(?:^|\s)'+$process+'(?:\s|$)') -and (Denied)){$killed=$true;break}
            Start-Sleep -Milliseconds 200
          }
          if(-not $killed){throw 'Observed Settings revocation did not terminate original PID with both grants denied.'}
          $ui=Dump 'location-after';$deny=@($ui.SelectNodes('//node') | Where-Object {$_.'resource-id' -match ':id/deny_radio_button$'})
          if($deny.Count -ne 1 -or $deny[0].checked -ne 'true'){throw 'Native deny selection was not confirmed.'}
          Image 'location-after'
          Native @('shell','run-as','ir.mci.mygame.p2e','touch',('cache/settings-location-revocation-stage-'+$nonce+'.after')) | Out-Null
          [ordered]@{runId=$nonce;stage=$phase;nativeMeCheckpoint=$true;originalPid=$process;originalPidTerminated=$true;bothPermissionsRevoked=$true;nativeDenyRadioConfirmed=$true;forceStopUsedForRevocation=$false;passingFlutterTestClaimed=$false;testApkSha256=(TestApkHash);continuationMarkerWritten=$true;time=[DateTime]::UtcNow.ToString('o')} | ConvertTo-Json | Set-Content -LiteralPath $receiptPath -Encoding utf8
        }else{
          if(-not (Denied)){throw 'Fresh Map must retain revoked permissions.'}
          Native @('shell','run-as','ir.mci.mygame.p2e','test','-f',('cache/settings-location-revocation-stage-'+$nonce+'.after')) | Out-Null
          $currentApk=TestApkHash
          if($currentApk -ne $priorApk){throw 'The identical installed test APK must continue after OS revocation.'}
          [ordered]@{runId=$nonce;stage=$phase;newPid=$process;freshMapForeground=$true;bothPermissionsDenied=$true;implicitPermissionUiObserved=$false;fixtureReauthenticates=$true;productionSessionPersistenceClaimed=$false;testApkSha256=$currentApk;sameInstalledTestApk=$true;appCacheContinuationRetained=$true} | ConvertTo-Json | Set-Content -LiteralPath $receiptPath -Encoding utf8
          Native @('shell','run-as','ir.mci.mygame.p2e','touch',('cache/settings-location-revoked-'+$nonce+'.ack')) | Out-Null
          # Settings denial normally returns denied immediately. If this OS
          # instead permits a fresh prompt, deny only its observed owned request.
          $deadline=[DateTime]::UtcNow.AddSeconds(40)
          while([DateTime]::UtcNow -lt $deadline){
            if(Select-String -LiteralPath $testLog -SimpleMatch ('LOCATION_REVOCATION_AFTER_DENIED_'+$nonce) -Quiet){return}
            if(Select-String -LiteralPath $testLog -SimpleMatch ('LOCATION_REVOCATION_EXPLICIT_REQUEST_'+$nonce) -Quiet){
              $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
              if($focus -match 'permissioncontroller.*GrantPermissionsActivity'){
                $ui=Dump 'reopened-request';$raw=$ui.OuterXml
                if($raw -notmatch 'MyGame' -or $raw -notmatch '(?i)location'){throw 'Reopened prompt must identify app and Location.'}
                $nodes=@($ui.SelectNodes('//node') | Where-Object {$_.'resource-id' -match ':id/permission_deny(_and_dont_ask_again)?_button$' -and $_.clickable -eq 'true'})
                if($nodes.Count -ne 1){throw 'One current native Deny required.'};TapNode $nodes[0]
              }
            }
            Start-Sleep -Milliseconds 200
          }
          throw 'Fresh explicit request did not confirm denied.'
        }
      }catch{
        [ordered]@{runId=$nonce;stage=$phase;passed=$false;error=$_.Exception.Message} | ConvertTo-Json | Set-Content -LiteralPath $receiptPath -Encoding utf8
        if($armed){Native @('shell','am','force-stop','ir.mci.mygame.p2e') | Out-Null};throw
      }
    }
    # flutter test rebuilds a generated bootstrap on every invocation. Drive's
    # supported application-binary input instead reuses the exact first APK.
    # Only the current cache marker advances the fixture across the OS kill.
    if($stage -eq 'before'){
      & flutter drive --driver=test_driver/settings_location_revocation_driver.dart --target=integration_test/settings_phase07_permission_revocation_test.dart -d $Device --no-pub --keep-app-running "--dart-define=SETTINGS_PERMISSION_REVOCATION_RUN=$runId" > $log 2>&1
    }else{
      & flutter drive --driver=test_driver/settings_location_revocation_driver.dart --target=integration_test/settings_phase07_permission_revocation_test.dart -d $Device --no-pub --keep-app-running "--use-application-binary=$testBinary" > $log 2>&1
    }
    $stageExit=$LASTEXITCODE
    if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5 | Out-Null}
    $observed=if(Test-Path -LiteralPath $receipt){Get-Content -LiteralPath $receipt -Raw | ConvertFrom-Json}else{$null}
    if($driver.State -ne 'Completed' -or $null -eq $observed -or $observed.runId -ne $runId){throw 'Native observer did not complete the current run.'}
    Receive-Job $driver | Out-Null;Remove-Job $driver;$driver=$null
    if($stage -eq 'before'){
      $first=$observed;$beforeExit=$stageExit
      if(-not $first.originalPidTerminated -or -not $first.bothPermissionsRevoked -or $stageExit -eq 0){throw 'OS-killed before checkpoint was not independently established.'}
      Copy-Item -LiteralPath $apk -Destination $testBinary -Force
      if((Get-FileHash -LiteralPath $testBinary -Algorithm SHA256).Hash.ToLowerInvariant() -ne $first.testApkSha256){throw 'Saved first-stage test binary does not match installed APK.'}
    }else{
      $second=$observed
      $passed=$stageExit -eq 0 -and $second.newPid -ne $first.originalPid -and $second.sameInstalledTestApk -and $second.appCacheContinuationRetained -and $second.bothPermissionsDenied -and (Select-String -LiteralPath $log -SimpleMatch 'LOCATION_REVOCATION_AFTER_MANUAL_HTTP_SAVE_CONFIRMED_WITHOUT_COORDINATE' -Quiet)
    }
  }
}finally{
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction Continue | Out-Null;Remove-Job $driver}
  if($prepared){
    Native @('shell','am','force-stop',$package) | Out-Null
    Native @('install','-r',$ordinary) | Out-Null
    $afterTest=Permissions
    foreach($permission in @('ACCESS_FINE_LOCATION','ACCESS_COARSE_LOCATION')){
      if($afterTest[$permission].granted){Native @('shell','pm','revoke',$package,('android.permission.'+$permission)) | Out-Null}
      $unowned=(($afterTest[$permission].flags -split '\|' | Where-Object {$_ -notin @('USER_SET','USER_FIXED')} | Sort-Object) -join '|')
      if($unowned -ne $before[$permission].flags){throw 'Unrelated permission flags changed; refusing to override them.'}
      Native @('shell','pm','clear-permission-flags',$package,('android.permission.'+$permission),'user-set','user-fixed') | Out-Null
    }
    Native @('shell','run-as',$package,'rm','-f',('cache/settings-location-revoked-'+$runId+'.ack')) | Out-Null
    Native @('shell','run-as',$package,'rm','-f',('cache/settings-location-revocation-stage-'+$runId+'.after')) | Out-Null
    $restored=Permissions
    foreach($permission in $before.Keys){if($restored[$permission].granted -ne $before[$permission].granted -or $restored[$permission].flags -ne $before[$permission].flags){throw 'Permission restoration mismatch.'}}
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((Native @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path.'}
    $hostHash=(Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant();$deviceHash=((Native @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;nativeRevocationScenarioPassed=$passed;beforeCheckpoint=$first;beforeStageExitCode=$beforeExit;beforeStagePassingTest=$false;afterStage=$second;afterStagePassingTests=$(if($passed){1}else{0});before=$before;afterTest=$afterTest;restored=$restored;originalPermissionsAndFlagsRestored=$true;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;productionSessionOrDraftPersistenceCertified=$false;providerDataCertified=$false;iosVerified=$false;phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence ($name+'-verdict.json')) -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native Settings revocation/relaunch verification did not pass; retained evidence is authoritative.'}
'Actual Settings revocation killed original PID; fresh Map denial/Manual HTTP Save passed; original permissions/flags/APK restored.'
