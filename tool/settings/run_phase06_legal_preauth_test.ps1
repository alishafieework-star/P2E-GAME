param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5554')
# D-310: actual guest Auth Entry links and one observed Android Back.
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$folder=Join-Path $root 'docs/reports/setting/evidence/phase-06'
$log=Join-Path $folder 'phase06-legal-preauth-native.log'
$errorLog=Join-Path $folder 'phase06-legal-preauth-stderr.log'
$observerPath=Join-Path $folder 'phase06-legal-preauth-observer.json'
$ordinary=Join-Path $root 'build/product-verification/phase06-legal-preauth-original.apk'
$run=[guid]::NewGuid().ToString('N')
function Native([string[]]$Arguments){$r=& $adb -s $Device @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments-join ' ')+'; '+($r-join ' '))};return $r}
function InstalledPath {
  $path=((Native @('shell','pm','path',$package))-replace '^package:','').Trim()
  if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path'}
  return $path
}
function Permissions {return @((Native @('shell','dumpsys','package',$package))|Where-Object {$_ -match '^\s+android\.permission\.[A-Z0-9_]+: granted='}|ForEach-Object {$_.Trim()}|Sort-Object)}
if((Native @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (Native @('shell','getprop','ro.build.version.sdk')).Trim() -ne '36' -or (Native @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_phone'){throw 'Named owned API36 emulator required'}
$before=Permissions
$originalHash=((Native @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
$known=Get-Content -Raw -LiteralPath (Join-Path $root 'docs/reports/setting/evidence/phase-07/phase07-address-stroke-native-verdict.json')|ConvertFrom-Json
if(-not $known.ordinaryRestored -or $known.installedSha256 -ne $originalHash){throw 'Expected verified ordinary main APK'}
Native @('pull',(InstalledPath),$ordinary)|Out-Null
if((Get-FileHash -LiteralPath $ordinary).Hash.ToLowerInvariant() -ne $originalHash){throw 'Original backup mismatch'}
@{runId=$run;device=$Device;api=36;permissions=$before;originalApkSha256=$originalHash}|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $folder 'phase06-legal-preauth-before.json') -Encoding utf8
$driver=$null;$native=$null;$nativeExit=$null;$passed=$false;$observed=$null;$result=$null;$restored=$false;$restoredHash=$null;$permissionsUnchanged=$false;$cleanupFailure=$null;$runnerFailure=$null;$captureExported=$false;$ownedCacheRemoved=$false
Push-Location $root
try {
  $driver=Start-Job -ArgumentList $adb,$Device,$log,$observerPath,$folder,$run -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$output,$evidence,$nonce)
    $ErrorActionPreference='Stop'
    function Adb([string[]]$Arguments){$r=& $testAdb -s $testDevice @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Observer command failed: '+($Arguments-join ' '))};return $r}
    try {
      $deadline=[DateTime]::UtcNow.AddMinutes(4);$ready=$false
      while([DateTime]::UtcNow -lt $deadline){
        if((Test-Path -LiteralPath $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch ('LEGAL_PREAUTH_NATIVE_BACK_'+$nonce) -Quiet)){$ready=$true;break}
        Start-Sleep -Milliseconds 150
      }
      if(-not $ready){throw 'No current-run Legal guest Back request'}
      $focus=(Adb @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
      if($focus -notmatch 'ir\.mci\.mygame\.p2e/.*MainActivity'){throw 'Observed MyGame Activity required before native Back'}
      Adb @('shell','screencap','-p','/data/local/tmp/mygame-legal-preauth.png')|Out-Null
      Adb @('pull','/data/local/tmp/mygame-legal-preauth.png',(Join-Path $evidence 'phase06-legal-preauth-before-native-back.png'))|Out-Null
      $focus=(Adb @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
      if($focus -notmatch 'ir\.mci\.mygame\.p2e/.*MainActivity'){throw 'Activity changed before native Back'}
      Adb @('shell','input','keyevent','KEYCODE_BACK')|Out-Null
      @{runId=$nonce;nativeBackDispatched=$true;observedFocus=$focus;action='KEYCODE_BACK';credentialsEntered=$false}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath $output -Encoding utf8
    }catch{
      @{runId=$nonce;nativeBackDispatched=$false;error=$_.Exception.Message}|ConvertTo-Json|Set-Content -LiteralPath $output -Encoding utf8
    }finally{Adb @('shell','rm','-f','/data/local/tmp/mygame-legal-preauth.png')|Out-Null}
  }
  $arguments=@('test','integration_test/settings_phase06_legal_preauth_test.dart','--no-pub','--no-uninstall','--reporter','expanded','-d',$Device,'--dart-define=BACKEND_MODE=fake',('--dart-define=SETTINGS_LEGAL_PREAUTH_RUN='+$run))
  $native=Start-Process -FilePath (Get-Command flutter -ErrorAction Stop).Source -ArgumentList $arguments -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError $errorLog -PassThru
  $deadline=[DateTime]::UtcNow.AddMinutes(7)
  while(-not $native.HasExited){
    if([DateTime]::UtcNow -gt $deadline){
      $owned=Get-CimInstance Win32_Process -Filter ('ProcessId='+$native.Id)
      if($null -eq $owned -or $owned.CommandLine -notlike ('*SETTINGS_LEGAL_PREAUTH_RUN='+$run+'*')){throw 'Owned runner identity changed; termination refused'}
      $native.Kill($true);break
    }
    Start-Sleep -Milliseconds 250;$native.Refresh()
  }
  $native.WaitForExit();$nativeExit=$native.ExitCode
  if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5|Out-Null}
  if(Test-Path -LiteralPath $observerPath){$observed=Get-Content -Raw -LiteralPath $observerPath|ConvertFrom-Json}
  $marker='LEGAL_PREAUTH_RESULT_'+$run+':'
  $line=Get-Content -LiteralPath $log|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
  if($null -ne $line){$result=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json}
  $passed=$nativeExit -eq 0 -and $null -ne $result -and $result.runId -eq $run -and $result.checks.draftAndAuthStateUnchanged -and $result.checks.noSessionCookiesCreated -and $result.checks.privacyNativeBackVerified -and $null -ne $observed -and $observed.runId -eq $run -and $observed.nativeBackDispatched
  if($passed){
    $expected='/data/user/0/'+$package+'/cache/settings-legal-preauth-'+$run
    if($result.captureDirectory -ne $expected -or @($result.captures.PSObject.Properties).Count -ne 3){throw 'Unexpected test capture directory/count; export refused'}
    foreach($name in @('terms','privacy','caller-return')){
      $metadata=$result.captures.$name
      if($null -eq $metadata -or $metadata.runId -ne $run){throw 'Missing current capture metadata'}
      $path=$expected+'/'+$name+'.png'
      $target=Join-Path $folder ('runtime/phase06-legal-preauth-'+$name+'.png')
      $read=Start-Process -FilePath $adb -ArgumentList @('-s',$Device,'exec-out','run-as',$package,'cat',$path) -WindowStyle Hidden -RedirectStandardOutput $target -PassThru
      if(-not $read.WaitForExit(15000)){throw 'Owned capture read deadline exceeded'}
      if($read.ExitCode -ne 0){throw 'Native capture read failed'}
      $png=[System.IO.File]::ReadAllBytes($target)
      if($png.Length -lt 8 -or ($png[0..7]-join ',') -ne '137,80,78,71,13,10,26,10'){throw 'Native capture PNG invalid'}
      $metadata|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $folder ('runtime/phase06-legal-preauth-'+$name+'.json')) -Encoding utf8
    }
    $result|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $folder 'phase06-legal-preauth-driver.json') -Encoding utf8
    $captureExported=$true
  }
} catch {$runnerFailure=$_.Exception.Message} finally {
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction SilentlyContinue|Out-Null;Remove-Job $driver}
  try {
    if($null -ne $result -and $result.runId -eq $run -and $result.captureDirectory -eq ('/data/user/0/'+$package+'/cache/settings-legal-preauth-'+$run)){
      foreach($name in @('terms','privacy','caller-return')){Native @('shell','run-as',$package,'rm',($result.captureDirectory+'/'+$name+'.png'))|Out-Null}
      Native @('shell','run-as',$package,'rmdir',$result.captureDirectory)|Out-Null
      $ownedCacheRemoved=$true
    }
    Native @('shell','am','force-stop',$package)|Out-Null
    Native @('install','-r',$ordinary)|Out-Null
    Copy-Item -LiteralPath $ordinary -Destination (Join-Path $root 'build/app/outputs/flutter-apk/app-debug.apk') -Force
    $restoredHash=((Native @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
    $restored=$restoredHash -eq $originalHash
    $after=Permissions
    $permissionsUnchanged=($before-join "`n") -eq ($after-join "`n")
    if(-not $restored -or -not $permissionsUnchanged){throw 'APK/permission restoration mismatch'}
  }catch{$cleanupFailure=$_.Exception.Message}
  [ordered]@{date=[DateTime]::UtcNow.ToString('o');decision='D-310';runId=$run;device=$Device;api=36;nativeExitCode=$nativeExit;nativeScenarioPassed=$passed;runnerPassed=($passed -and $captureExported -and $ownedCacheRemoved -and $restored -and $permissionsUnchanged -and $null -eq $cleanupFailure -and $null -eq $runnerFailure);runnerFailure=$runnerFailure;captureExported=$captureExported;ownedCaptureCacheRemoved=$ownedCacheRemoved;cleanupFailure=$cleanupFailure;driver=$result;observer=$observed;originalApkSha256=$originalHash;restoredApkSha256=$restoredHash;ordinaryRestored=$restored;integrationHostRetained=(-not $restored);permissionsUnchanged=$permissionsUnchanged;automaticFrameworkUninstallEnabled=$false;dataResetPerformed=$false;authenticationSubmitted=$false;iosVerified=$false;visualAccepted=$false;phaseGate='IN_PROGRESS'}|ConvertTo-Json -Depth 9|Set-Content -LiteralPath (Join-Path $folder 'phase06-legal-preauth-verdict.json') -Encoding utf8
  Pop-Location
}
if($null -ne $cleanupFailure){throw ('Native cleanup failed: '+$cleanupFailure)}
if($null -ne $runnerFailure){throw ('Native runner failed: '+$runnerFailure)}
if(-not $passed){throw 'Native guest Legal verification failed; inspect retained evidence'}
'PASS: real guest Auth Entry links, initial Legal documents, draft/caller retention and observed Android Back; original APK restored.'
