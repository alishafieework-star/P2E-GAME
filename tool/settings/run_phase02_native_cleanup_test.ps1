param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5556')
# D-307: native proof only on the named fresh owned API28 fixture.
$ErrorActionPreference='Stop'
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-02'
$nativeLog=Join-Path $evidence 'phase02-native-cleanup.log'
$nativeErrorLog=Join-Path $evidence 'phase02-native-cleanup-stderr.log'
$ordinary=Join-Path $projectRoot 'build/product-verification/phase02-native-cleanup-original.apk'
$runId=[guid]::NewGuid().ToString('N')
function AdbChecked([string[]]$Arguments){
  $r=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android fixture command failed: '+($Arguments -join ' '))}
  return $r
}
function InstalledPath {
  $path=((AdbChecked @('shell','pm','path',$package))-replace '^package:','').Trim()
  if($path -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
  return $path
}
function PermissionLines {
  return @((AdbChecked @('shell','dumpsys','package',$package))|Where-Object {$_ -match '^\s+android\.permission\.[A-Z0-9_]+: granted='}|ForEach-Object {$_.Trim()}|Sort-Object)
}
function AppEntries([string]$folder='.') {
  return @(((AdbChecked @('shell','run-as',$package,'ls','-A',$folder))-join "`n")-split '\s+'|Where-Object {$_})
}
function AssertEngineData([bool]$AfterTest){
  $items=AppEntries
  $allowed=@('app_flutter','cache','code_cache','files')
  if($AfterTest){$allowed+=@('app_webview','shared_prefs','app_textures')}
  if(@($items|Where-Object {$_ -notin $allowed}).Count){throw 'Unknown app data; fixture/reset refused.'}
  if($items -contains 'files'){
    if(@((AppEntries 'files')|Where-Object {$_ -ne 'profileInstalled'}).Count){throw 'User/credential/financial files; reset refused.'}
  }
  if($items -contains 'app_flutter'){
    if(@((AppEntries 'app_flutter')|Where-Object {$_ -ne 'flutter_assets' -and $_ -notmatch '^res_timestamp-\d+-\d+$'}).Count){throw 'Unknown Flutter data; reset refused.'}
  }
  if($AfterTest -and $items -contains 'shared_prefs'){
    if(@((AppEntries 'shared_prefs')|Where-Object {$_ -notin @('WebViewChromiumPrefs.xml','WebViewChromiumPrefs.xml.bak')}).Count){throw 'Unknown preferences; reset refused.'}
  }
  if($AfterTest -and $items -contains 'app_textures' -and (AppEntries 'app_textures').Count){throw 'Nonempty texture directory; reset refused.'}
  if($AfterTest){
    $allowedCaches=@{cache=@('WebView','org.chromium.android_webview');code_cache=@()}
    foreach($folder in @('cache','code_cache')){
      if($items -contains $folder -and @((AppEntries $folder)|Where-Object {$_ -notin $allowedCaches[$folder]}).Count){throw 'Unknown cache files; reset refused.'}
    }
  }
  if(-not $AfterTest){
    foreach($folder in @('cache','code_cache')){if($items -contains $folder -and (AppEntries $folder).Count){throw 'Existing cache; native fixture refused.'}}
  }
  return $items
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim() -ne '28' -or (AdbChecked @('shell','am','get-current-user')).Trim() -ne '0' -or (AdbChecked @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_settings_api28'){throw 'Named owned API28/user0 emulator required.'}
$beforeData=AssertEngineData $false
$beforePermissions=PermissionLines
if(($beforePermissions-join "`n") -match 'USER_SET|USER_FIXED|POLICY_FIXED|SYSTEM_FIXED|android.permission.(ACCESS_COARSE_LOCATION|ACCESS_FINE_LOCATION|WRITE_EXTERNAL_STORAGE|READ_EXTERNAL_STORAGE): granted=true'){throw 'Existing permission choices/grants; fixture refused.'}
$originalInstalled=InstalledPath
$originalHash=((AdbChecked @('shell','sha256sum',$originalInstalled))-split '\s+')[0].ToLowerInvariant()
$known=Get-Content (Join-Path $projectRoot 'docs/reports/setting/evidence/phase-03/phase03-legacy-gallery-verdict.json') -Raw|ConvertFrom-Json
if(-not $known.nativeScenarioPassed -or $originalHash -ne $known.installedSha256){throw 'Original ordinary APK must match the retained verified main build.'}
AdbChecked @('pull',$originalInstalled,$ordinary)|Out-Null
if((Get-FileHash $ordinary -Algorithm SHA256).Hash.ToLowerInvariant() -ne $originalHash){throw 'Original backup hash mismatch.'}
$nativeExit=$null;$timedOut=$false;$passed=$false;$result=$null;$reset=$false;$afterData=@();$restoredHash=$null;$ordinaryRestored=$false;$cleanupFailure=$null;$restoredData=@();$restoredPermissions=@()
[ordered]@{runId=$runId;device=$Device;api=28;beforeData=$beforeData;beforePermissions=$beforePermissions;originalApkSha256=$originalHash}|ConvertTo-Json -Depth 5|Set-Content (Join-Path $evidence 'phase02-native-cleanup-before.json') -Encoding utf8
Push-Location $projectRoot
try {
  $flutter=(Get-Command flutter -ErrorAction Stop).Source
  $arguments=@('test','integration_test/settings_phase02_native_cleanup_test.dart','-d',$Device,'--no-pub','--no-uninstall','--reporter','expanded',('--dart-define=SETTINGS_NATIVE_WEBVIEW_RUN='+$runId))
  $native=Start-Process -FilePath $flutter -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -RedirectStandardOutput $nativeLog -RedirectStandardError $nativeErrorLog -PassThru
  $deadline=[DateTime]::UtcNow.AddMinutes(7)
  while(-not $native.HasExited){
    if([DateTime]::UtcNow -gt $deadline){
      $process=Get-CimInstance Win32_Process -Filter ('ProcessId='+$native.Id)
      if($null -eq $process -or $process.CommandLine -notlike ('*SETTINGS_NATIVE_WEBVIEW_RUN='+$runId+'*')){throw 'Owned runner identity changed; termination refused.'}
      $native.Kill($true);$timedOut=$true;break
    }
    Start-Sleep -Milliseconds 200
    $native.Refresh()
  }
  $native.WaitForExit();$nativeExit=$native.ExitCode
  $marker='SETTINGS_NATIVE_WEBVIEW_RESULT_'+$runId+':'
  $line=Get-Content -LiteralPath $nativeLog|Where-Object {$_.Contains($marker)}|Select-Object -Last 1
  if($null -ne $line){$result=$line.Substring($line.IndexOf($marker)+$marker.Length)|ConvertFrom-Json}
  $passed=$nativeExit -eq 0 -and -not $timedOut -and $null -ne $result -and $result.realNativeStageUsed -and $result.firstCookieAndStorageSeeded -and $result.nativeSeedReadBackVerified -and $result.negativeControlWithoutCleanupVerified -and $result.negativeControlBothStoresRetained -and $result.gameEndedBeforeCleanup -and $result.nativeCookieRemoved -and $result.nextStageLocalStorageAndCookieAbsent
  [ordered]@{runId=$runId;nativeExitCode=$nativeExit;nativeAssertionsPassed=$passed;result=$result}|ConvertTo-Json -Depth 6|Set-Content (Join-Path $evidence 'phase02-native-cleanup-execution.json') -Encoding utf8
} finally {
  try {
  AdbChecked @('shell','am','force-stop',$package)|Out-Null
  AdbChecked @('install','-r',$ordinary)|Out-Null
  Copy-Item $ordinary (Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk') -Force
  $restoredHash=((AdbChecked @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
  if($restoredHash -ne $originalHash){throw 'Original APK restoration mismatch.'}
  $ordinaryRestored=$true
  $afterData=AssertEngineData $true
  $afterPermissions=PermissionLines
  if(($beforePermissions-join "`n") -ne ($afterPermissions-join "`n")){throw 'Unexpected permission mutation; reset refused.'}
  # Before data was strictly empty engine data; post data is bounded to this
  # native probe's WebView engine files. This cleanup is not deletion proof.
  AdbChecked @('uninstall',$package)|Out-Null
  AdbChecked @('install',$ordinary)|Out-Null
  $reset=$true
  $restoredPermissions=PermissionLines
  if(($beforePermissions-join "`n") -ne ($restoredPermissions-join "`n")){throw 'Original permission restoration mismatch.'}
  $restoredData=AssertEngineData $false
  $restoredHash=((AdbChecked @('shell','sha256sum',(InstalledPath)))-split '\s+')[0].ToLowerInvariant()
  if($restoredHash -ne $originalHash){throw 'Original APK restoration mismatch.'}
  } catch {$cleanupFailure=$_.Exception.Message}
  [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;device=$Device;api=28;nativeExitCode=$nativeExit;runnerDeadlineExceeded=$timedOut;nativeCleanupScenarioPassed=$passed;runnerPassed=($passed -and $null -eq $cleanupFailure -and $reset);cleanupFailure=$cleanupFailure;nativeResult=$result;beforeData=$beforeData;afterTestData=$afterData;fixturePackageReset=$reset;resetWasNotUsedAsDeletionProof=$true;restoredData=$restoredData;beforePermissions=$beforePermissions;restoredPermissions=$restoredPermissions;originalApkSha256=$originalHash;restoredApkSha256=$restoredHash;integrationHostRetained=(-not $ordinaryRestored);accountSwitcherUiVerified=$false;processRestartRecoveryVerified=$false;iosVerified=$false;finalVisualAccepted=$false;phaseStatus='CLOSED_WITH_VERIFICATION_EXCEPTIONS'}|ConvertTo-Json -Depth 8|Set-Content (Join-Path $evidence 'phase02-native-cleanup-verdict.json') -Encoding utf8
  Pop-Location
}
if($null -ne $cleanupFailure){throw ('Native fixture cleanup failed: '+$cleanupFailure)}
if(-not $passed){throw 'Native Stage/WebView cleanup did not pass; inspect retained logs.'}
'Native Stage cookie/localStorage cleanup passed; original APK/permissions and fresh fixture state restored.'
