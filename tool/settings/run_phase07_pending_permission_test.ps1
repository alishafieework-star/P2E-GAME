param([string]$Device='emulator-5554', [string]$EvidenceName='phase07-permission-pending')
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$' -or $EvidenceName -notmatch '^phase07-[a-z-]+$'){throw 'Invalid emulator/evidence scope.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot ('build/product-verification/'+$EvidenceName+'-ordinary.apk')
$nativeLog=Join-Path $evidence ($EvidenceName+'-native.log')
$driverLog=Join-Path $evidence ($EvidenceName+'-driver.json')
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android test command failed: '+($Arguments -join ' '))}
  return $output
}
function PermissionSnapshot {
  # PackageManager can briefly omit runtime metadata just after APK replacement.
  # Wait for readable evidence; never infer or mutate a permission state.
  for($attempt=0;$attempt -lt 20;$attempt++){
    $dump=(AdbChecked @('shell','dumpsys','package',$package)) -join "`n"
    $result=@{}
    foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
      $match=[regex]::Match($dump,('android\.permission\.'+$permission+':\s*granted=(true|false),\s*flags=\[([^\]]*)\]'))
      if(-not $match.Success){break}
      $result[$permission]=[ordered]@{granted=$match.Groups[1].Value -eq 'true';flags=($match.Groups[2].Value -replace '\s+','').Trim()}
    }
    if($result.Count -eq 2){return $result}
    Start-Sleep -Milliseconds 250
  }
  throw 'Permission snapshot unavailable after bounded PackageManager retries.'
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Target is not an owned emulator.'}
Push-Location $projectRoot
$prepared=$false;$driver=$null;$passed=$false;$before=$null
try{
  # Save a fresh ordinary entrypoint, never a leftover integration APK.
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence ($EvidenceName+'-product-build.log')) 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary product build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  AdbChecked @('install','-r',$ordinary) | Out-Null
  $before=PermissionSnapshot
  foreach($entry in $before.Values){
    if($entry.granted -or $entry.flags -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED'){throw 'Fixture requires an unconfigured emulator permission; existing choices are preserved.'}
  }
  $before | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $evidence ($EvidenceName+'-permissions-before.json')) -Encoding utf8
  $prepared=$true
  # A stopped earlier test can leave its own permission Activity in its task.
  # Reset only the ordinary app's task before Flutter launches the fresh host.
  AdbChecked @('shell','input','keyevent','KEYCODE_HOME') | Out-Null
  AdbChecked @('shell','am','start','-f','0x10000000','--activity-clear-task','-n',($package+'/.MainActivity')) | Out-Null
  AdbChecked @('shell','am','force-stop',$package) | Out-Null
  # No pm grant/revoke, permission-button tap, AppOps, settings or GPS mutation.
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$driverLog -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$verdictPath)
    $deadline=[DateTime]::UtcNow.AddMinutes(5)
    $requested=$false;$observed=$false
    while([DateTime]::UtcNow -lt $deadline){
      if((Test-Path -LiteralPath $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch 'LOCATION_PENDING_REQUESTED' -Quiet)){$requested=$true}
      if($requested){
        $focus=(& $testAdb -s $testDevice shell dumpsys window | Select-String 'mCurrentFocus').Line
        if($focus -match '(com\.google\.android\.permissioncontroller|com\.android\.permissioncontroller)' -and $focus -match 'GrantPermissionsActivity'){
          $observed=$true
          $activities=(& $testAdb -s $testDevice shell dumpsys activity activities) -join "`n"
          $taskIds=@([regex]::Matches($activities,'ActivityRecord\{[^}]*permissioncontroller/\S*GrantPermissionsActivity\s+t(\d+)') | ForEach-Object {$_.Groups[1].Value} | Sort-Object -Unique)
          if($taskIds.Count -ne 1 -or $activities -notmatch ('ir\.mci\.mygame\.p2e/\.MainActivity\s+t'+$taskIds[0]+'\b')){throw 'One observed permission task owned by the test Activity is required.'}
          $taskId=$taskIds[0]
          $ackMatches=@([regex]::Matches((Get-Content -Raw -LiteralPath $testLog),'LOCATION_PENDING_ACK_([a-f0-9]{32})') | ForEach-Object {$_.Groups[1].Value} | Sort-Object -Unique)
          if($ackMatches.Count -ne 1){throw 'One current native test nonce is required.'}
          $ack=$ackMatches[0]
          & $testAdb -s $testDevice shell input keyevent KEYCODE_HOME | Out-Null
          if($LASTEXITCODE -ne 0){throw 'Home navigation failed.'}
          [ordered]@{observedPrompt=$true;activity='GrantPermissionsActivity';action='KEYCODE_HOME';resumed=$false;permissionChoiceAction='NONE';locationFixSupplied=$false;time=[DateTime]::UtcNow.ToString('o')} | ConvertTo-Json | Set-Content -LiteralPath $verdictPath -Encoding utf8
          Start-Sleep -Seconds 2
          # Resume the observed task, as Recents would. Starting MainActivity
          # under singleTop can create a second engine above the native dialog.
          & $testAdb -s $testDevice shell am task focus $taskId | Out-Null
          if($LASTEXITCODE -ne 0){throw 'Owned test task resume failed.'}
          $returnedTask=(& $testAdb -s $testDevice shell dumpsys activity activities) -join "`n"
          if($returnedTask -notmatch ('(?:topResumedActivity|mResumedActivity)[^\r\n]*\bt'+$taskId+'\b')){throw 'Observed owned task is not foreground after focus.'}
          [ordered]@{observedPrompt=$true;activity='GrantPermissionsActivity';action='KEYCODE_HOME_THEN_RESUME_OWN_TEST';ownedTaskForeground=$true;resumedTaskId=$taskId;resumeMethod='focus observed task; no new MainActivity';flutterResumedClaimed=$false;ackNonce=$ack;permissionChoiceAction='NONE';locationFixSupplied=$false;time=[DateTime]::UtcNow.ToString('o')} | ConvertTo-Json | Set-Content -LiteralPath $verdictPath -Encoding utf8
          & $testAdb -s $testDevice shell run-as ir.mci.mygame.p2e touch ('cache/settings-location-pending-'+$ack+'.ack') | Out-Null
          if($LASTEXITCODE -ne 0){throw 'Scoped native task acknowledgement failed.'}
          return
        }
      }
      Start-Sleep -Milliseconds 250
    }
    [ordered]@{observedPrompt=$observed;requestMarker=$requested;action='NONE';permissionChoiceAction='NONE';error='No verified permission Activity before deadline'} | ConvertTo-Json | Set-Content -LiteralPath $verdictPath -Encoding utf8
    throw 'Native permission Activity was not observed.'
  }
  & flutter test integration_test/settings_phase07_pending_permission_test.dart -d $Device --no-pub --reporter expanded > $nativeLog 2>&1
  $passed=$LASTEXITCODE -eq 0
  if($driver.State -eq 'Running'){Wait-Job -Job $driver -Timeout 10 | Out-Null}
  $driverResult=if(Test-Path -LiteralPath $driverLog){Get-Content -Raw -LiteralPath $driverLog | ConvertFrom-Json}else{$null}
  $passed=$passed -and $null -ne $driverResult -and $driverResult.observedPrompt -and $driverResult.action -eq 'KEYCODE_HOME_THEN_RESUME_OWN_TEST'
}finally{
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job -Job $driver};Receive-Job -Job $driver -ErrorAction SilentlyContinue | Out-Null;Remove-Job -Job $driver}
  if($prepared){
    # Clear only this temporary app's task before restoring it, including a
    # native prompt Activity that may outlive its initiating test process.
    AdbChecked @('shell','input','keyevent','KEYCODE_HOME') | Out-Null
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    AdbChecked @('install','-r',$ordinary) | Out-Null
    AdbChecked @('shell','am','start','-f','0x10000000','--activity-clear-task','-n',($package+'/.MainActivity')) | Out-Null
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    $after=PermissionSnapshot
    $permissionStateUnchanged=$true
    foreach($permission in $before.Keys){
      if($after[$permission].granted -ne $before[$permission].granted -or $after[$permission].flags -ne $before[$permission].flags){$permissionStateUnchanged=$false}
    }
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((AdbChecked @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path.'}
    $hostHash=(Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');nativeCancellationPassed=$passed;before=$before;after=$after;permissionStateUnchanged=$permissionStateUnchanged;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;ordinaryTaskResetForCleanup=$true;leftOrdinaryAppForeground=$false;permissionChoiceAction='NONE';grantRevokeCommands='NONE';promptAcceptanceOrDenialCertified=$false} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $evidence ($EvidenceName+'-verdict.json')) -Encoding utf8
    if(-not $permissionStateUnchanged){throw 'Permission state/flags changed; evidence saved and no automatic override attempted.'}
  }
  Pop-Location
}
if(-not $passed){throw ('Native pending-permission cancellation did not pass: '+$nativeLog)}
Write-Output 'Pending permission request cancelled on background; no permission choice/flags changed; ordinary APK restored.'
