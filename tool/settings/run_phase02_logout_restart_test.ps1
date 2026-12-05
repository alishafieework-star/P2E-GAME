param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5554')
# D-311: one owned fixture across a planned application process kill.
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$folder=Join-Path $root 'docs/reports/setting/evidence/phase-02'
$name='phase02-logout-restart'
$run=[guid]::NewGuid().ToString('N')
$ownedRoot='files/settings-logout-restart-'+$run
$ordinary=Join-Path $root ('build/product-verification/'+$name+'-ordinary.apk')
$testBinary=Join-Path $root ('build/product-verification/'+$name+'-test.apk')
function Native([string[]]$Arguments){
  $r=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Owned Android command failed: '+($Arguments -join ' ')+'; '+($r -join ' '))}
  return $r
}
function InstalledPath {
  $path=((Native @('shell','pm','path',$package))-replace '^package:','').Trim()
  if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path'}
  return $path
}
function InstalledHash {return ((Native @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()}
function Permissions {return @((Native @('shell','dumpsys','package',$package))|Where-Object {$_ -match '^\s+android\.permission\.[A-Z0-9_]+: granted='}|ForEach-Object {$_.Trim()}|Sort-Object)}
function StopOwnedRunner($process){
  $process.Refresh()
  if($process.HasExited){return}
  $identity=Get-CimInstance Win32_Process -Filter ('ProcessId='+$process.Id)
  if($null -eq $identity -or $identity.CommandLine -notlike ('*'+$run+'*')){throw 'Refusing to stop an unowned runner'}
  $process.Kill($true)
  $process.WaitForExit()
}
function ExportPng {
  $info=[Diagnostics.ProcessStartInfo]::new($adb)
  $info.UseShellExecute=$false;$info.RedirectStandardOutput=$true;$info.RedirectStandardError=$true
  foreach($arg in @('-s',$Device,'exec-out','run-as',$package,'cat',($ownedRoot+'/startup-retry.png'))){$info.ArgumentList.Add($arg)}
  $process=[Diagnostics.Process]::Start($info)
  $destination=Join-Path $folder ('runtime/'+$name+'-native-retry.png')
  $stream=[IO.File]::Create($destination)
  try{$process.StandardOutput.BaseStream.CopyTo($stream)}finally{$stream.Dispose()}
  $process.WaitForExit()
  if($process.ExitCode -ne 0){throw $process.StandardError.ReadToEnd()}
  $bytes=[IO.File]::ReadAllBytes($destination)
  if($bytes.Length -lt 24 -or [Convert]::ToHexString($bytes[0..7]) -ne '89504E470D0A1A0A'){throw 'Native export is not a PNG'}
}
function RemoveOwnedFixture {
  if($ownedRoot -notmatch '^files/settings-logout-restart-[a-f0-9]{32}$'){throw 'Unexpected fixture root'}
  & $adb -s $Device shell run-as $package test -d $ownedRoot 2>$null
  if($LASTEXITCODE -ne 0){return}
  $links=@(Native @('shell','run-as',$package,'find',$ownedRoot,'-type','l'))
  if(($links -join '').Trim()){throw 'Fixture contains a symlink; cleanup refused'}
  $files=@(Native @('shell','run-as',$package,'find',$ownedRoot,'-type','f'))
  foreach($file in $files){
    $relative=$file.Substring($ownedRoot.Length+1)
    if($file -notlike ($ownedRoot+'/*') -or $relative -notmatch '^(checkpoint\.json|startup-retry\.png|recovery/(confirmed-logout__[a-f0-9]{64}|pending-operations|push-unbind-retries)\.json|cache/account__[a-f0-9]{64}__game__en__private\.json)$'){throw 'Unknown fixture file; cleanup refused'}
  }
  foreach($file in $files){Native @('shell','run-as',$package,'rm','-f',$file)|Out-Null}
  foreach($suffix in @('cache','recovery')){
    & $adb -s $Device shell run-as $package test -d ($ownedRoot+'/'+$suffix) 2>$null
    if($LASTEXITCODE -eq 0){Native @('shell','run-as',$package,'rmdir',($ownedRoot+'/'+$suffix))|Out-Null}
  }
  Native @('shell','run-as',$package,'rmdir',$ownedRoot)|Out-Null
}
if((Native @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (Native @('shell','getprop','ro.build.version.sdk')).Trim() -ne '36' -or (Native @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_phone'){throw 'Named owned API36 emulator required'}
$before=Permissions
$originalHash=InstalledHash
$known=Get-Content -Raw -LiteralPath (Join-Path $folder 'phase02-durable-logout-ordinary-apk.json')|ConvertFrom-Json
if(-not $known.buildAndInstallVerified -or $known.installedSha256 -ne $originalHash){throw 'Expected verified current ordinary APK'}
Native @('pull',(InstalledPath),$ordinary)|Out-Null
if((Get-FileHash -LiteralPath $ordinary).Hash.ToLowerInvariant() -ne $originalHash){throw 'Ordinary backup hash mismatch'}
@{run=$run;device=$Device;api=36;originalSha256=$originalHash;permissions=$before;ownedRoot=$ownedRoot}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ($name+'-before.json')) -Encoding utf8
$native=$null;$first=$null;$second=$null;$result=$null;$firstExit=$null;$secondExit=$null
$passed=$false;$restored=$false;$removed=$false;$exported=$false;$failure=$null;$cleanupFailure=$null;$testHash=$null
Push-Location $root
try{
  foreach($stage in @('before','after')){
    $log=Join-Path $folder ($name+'-'+$stage+'.log')
    $stderr=Join-Path $folder ($name+'-'+$stage+'-stderr.log')
    $arguments=@('drive','--driver=test_driver/settings_logout_restart_driver.dart','--target=integration_test/settings_phase02_logout_restart_test.dart','-d',$Device,'--no-pub','--no-start-paused','--keep-app-running',('--dart-define=SETTINGS_LOGOUT_RESTART_RUN='+$run))
    if($stage -eq 'after'){$arguments+=('--use-application-binary='+$testBinary)}
    $native=Start-Process -FilePath 'D:/tools/flutter/bin/flutter.bat' -ArgumentList $arguments -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError $stderr -PassThru
    $deadline=[DateTime]::UtcNow.AddMinutes(7);$killedAt=$null
    while(-not $native.HasExited){
      if($stage -eq 'before' -and $null -eq $first -and (Test-Path -LiteralPath $log)){
        $marker='LOGOUT_RESTART_CHECKPOINT_'+$run+':'
        $line=Get-Content -LiteralPath $log|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
        if($null -ne $line){
          $checkpoint=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json
          $currentPid=(Native @('shell','pidof',$package) -join '').Trim()
          if($checkpoint.run -ne $run -or $currentPid -ne [string]$checkpoint.originalPid -or $checkpoint.logoutRequests -ne 1 -or -not $checkpoint.receiptWrittenByActualLogout){throw 'Current checkpoint/PID/logout count mismatch'}
          Native @('shell','run-as',$package,'test','-f',($ownedRoot+'/checkpoint.json'))|Out-Null
          $testHash=InstalledHash
          Native @('pull',(InstalledPath),$testBinary)|Out-Null
          if((Get-FileHash -LiteralPath $testBinary).Hash.ToLowerInvariant() -ne $testHash){throw 'Saved test APK mismatch'}
          Native @('shell','am','force-stop',$package)|Out-Null
          $remaining=(& $adb -s $Device shell pidof $package 2>$null) -join ' '
          if($remaining -match ('(?:^|\s)'+$currentPid+'(?:\s|$)')){throw 'Original process survived planned force-stop'}
          $first=@{run=$run;originalPid=$currentPid;originalPidTerminated=$true;plannedForceStop=$true;checkpoint=$checkpoint;testApkSha256=$testHash;passingTestClaimed=$false}
          $first|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ($name+'-kill-observer.json')) -Encoding utf8
          $killedAt=[DateTime]::UtcNow
        }
      }
      if($null -ne $killedAt -and [DateTime]::UtcNow -gt $killedAt.AddSeconds(30)){StopOwnedRunner $native;break}
      if([DateTime]::UtcNow -gt $deadline){StopOwnedRunner $native;throw ('Current '+$stage+' runner deadline exceeded')}
      Start-Sleep -Milliseconds 250;$native.Refresh()
    }
    $native.WaitForExit();$code=$native.ExitCode;$native=$null
    if($stage -eq 'before'){
      $firstExit=$code
      if($null -eq $first -or $code -eq 0){throw 'Killed checkpoint must not be counted as a passing test'}
    }else{
      $secondExit=$code
      $marker='LOGOUT_RESTART_RESULT_'+$run+':'
      $line=Get-Content -LiteralPath $log|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
      if($null -eq $line -or $code -ne 0){throw 'Fresh process did not produce a passing current result'}
      $result=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json
      $newPid=(Native @('shell','pidof',$package) -join '').Trim()
      $second=@{newPid=$newPid;testApkSha256=(InstalledHash);sameSavedApk=((InstalledHash) -eq $testHash)}
      if($result.run -ne $run -or $newPid -ne [string]$result.newPid -or $newPid -eq $first.originalPid -or -not $second.sameSavedApk -or $result.recoveryRequests -ne 0 -or -not $result.receiptRemovedAfterSuccess -or -not $result.pendingReferencePreservedAndHidden -or -not $result.guestPreserved){throw 'Fresh-process result/identity invariant failed'}
      $result|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ($name+'-execution.json')) -Encoding utf8
      ExportPng;$exported=$true;$passed=$true
    }
  }
}catch{$failure=$_.Exception.Message}
finally{
  try{
    if($null -ne $native){StopOwnedRunner $native}
    Native @('shell','am','force-stop',$package)|Out-Null
    Native @('install','-r',$ordinary)|Out-Null
    if((InstalledHash) -ne $originalHash){throw 'Ordinary APK restoration mismatch'}
    Copy-Item -LiteralPath $ordinary -Destination (Join-Path $root 'build/app/outputs/flutter-apk/app-debug.apk') -Force
    $restored=$true
    RemoveOwnedFixture;$removed=$true
    $afterPermissions=Permissions
    if(($before -join "`n") -ne ($afterPermissions -join "`n")){throw 'Permission grants/flags changed'}
  }catch{$cleanupFailure=$_.Exception.Message}
  $overall=$passed -and $restored -and $removed -and $exported -and $null -eq $failure -and $null -eq $cleanupFailure
  @{run=$run;device=$Device;api=36;nativeScenarioPassed=$overall;beforeCheckpoint=$first;beforeExit=$firstExit;beforePassingTest=$false;afterProcess=$second;afterExit=$secondExit;execution=$result;ordinaryRestored=$restored;ordinarySha256=$originalHash;ownedFixtureRemoved=$removed;captureExported=$exported;permissionsUnchanged=($null -eq $cleanupFailure);applicationDataCleared=$false;productionCookiePersistenceClaimed=$false;realNativeWebViewCleanupClaimed=$false;iosVerified=$false;phasePassClaimed=$false;failure=$failure;cleanupFailure=$cleanupFailure}|ConvertTo-Json -Depth 9|Set-Content -LiteralPath (Join-Path $folder ($name+'-verdict.json')) -Encoding utf8
  Pop-Location
}
if(-not $overall){throw ('Native restart verification incomplete: '+$failure+'; cleanup: '+$cleanupFailure)}
'Actual two-process receipt replay/Retry passed; ordinary APK/permissions restored and exact owned fixture removed.'
