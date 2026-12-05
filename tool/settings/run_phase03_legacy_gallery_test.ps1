param([ValidatePattern('^emulator-\d+$')][string]$Device='emulator-5556')
# D-305 / PE-009: owned API28 fixture; no production permission bypass.
$ErrorActionPreference='Stop'
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-03'
$nativeLog=Join-Path $evidence 'phase03-legacy-gallery-native.log'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot 'build/product-verification/phase03-legacy-gallery-ordinary.apk'
$runId=[guid]::NewGuid().ToString('N')
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android fixture command failed: '+($Arguments -join ' '))}
  return $output
}
function PermissionSnapshot {
  $dump=(AdbChecked @('shell','dumpsys','package',$package))-join "`n"
  if([regex]::Matches($dump,'(?m)^\s+User \d+:.*installed=true').Count -ne 1 -or $dump -notmatch 'runtime permissions:'){throw 'Single installed-user runtime metadata required.'}
  $result=@{}
  foreach($permission in @('WRITE_EXTERNAL_STORAGE','READ_EXTERNAL_STORAGE','ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
    if($dump -notmatch ('(?m)^\s+android\.permission\.'+$permission+'\s*$')){throw 'Requested manifest permission missing.'}
    # AOSP Android9 Settings.permissionFlagsToString returns an empty string
    # for zero flags; an explicit granted=true/false line can omit flags=.
    $records=[regex]::Matches($dump,('(?m)^[ \t]+android\.permission\.'+$permission+': granted=(true|false)(?:, flags=\[([^\]\r\n]*)\])?[ \t]*\r?$'))
    if($records.Count -gt 1){throw 'Ambiguous permission record.'}
    if($records.Count -eq 1){
      $result[$permission]=@{granted=($records[0].Groups[1].Value -eq 'true');flags=(($records[0].Groups[2].Value -split '[|\s]+'|Where-Object {$_}|Sort-Object)-join '|')}
    }elseif($dump -match ('(?m)^\s+android\.permission\.'+$permission+':')){throw 'Malformed permission record.'}
    else{$result[$permission]=@{granted=$false;flags=''}}
  }
  return $result
}
function AssertDisposableData {
  $items=@(((AdbChecked @('shell','run-as',$package,'ls','-A'))-join "`n")-split '\s+'|Where-Object {$_})
  if(@($items|Where-Object {$_ -notin @('app_flutter','cache','code_cache','files')}).Count){throw 'Configured app data; package cleanup refused.'}
  if($items -contains 'files'){
    $files=@(((AdbChecked @('shell','run-as',$package,'ls','-A','files'))-join "`n")-split '\s+'|Where-Object {$_})
    if(@($files|Where-Object {$_ -ne 'profileInstalled'}).Count){throw 'User documents present; cleanup refused.'}
  }
  if($items -contains 'app_flutter'){
    $assets=@(((AdbChecked @('shell','run-as',$package,'ls','-A','app_flutter'))-join "`n")-split '\s+'|Where-Object {$_})
    if(@($assets|Where-Object {$_ -ne 'flutter_assets' -and $_ -notmatch '^res_timestamp-\d+-\d+$'}).Count){throw 'Unknown Flutter data; cleanup refused.'}
  }
  foreach($folder in @('cache','code_cache')){
    if($items -contains $folder -and ((AdbChecked @('shell','run-as',$package,'ls','-A',$folder))-join "`n").Trim()){throw 'Nonempty app cache; cleanup refused.'}
  }
}
function MediaRows {
  $raw=AdbChecked @('shell','content','query','--uri','content://media/external/images/media','--projection','_id:_display_name:_data')
  $rows=@()
  foreach($line in $raw){
    if($line -notmatch 'My-Game-Invite-'){continue}
    $match=[regex]::Match($line,'^Row:\s+\d+\s+_id=(\d+), _display_name=(My-Game-Invite-[a-fA-F0-9-]+\.png), _data=(/storage/emulated/0/Pictures/[^,]+)$')
    if(-not $match.Success -or $match.Groups[3].Value -ne ('/storage/emulated/0/Pictures/'+$match.Groups[2].Value)){throw 'Unexpected Gallery fixture path.'}
    $rows+=@{id=$match.Groups[1].Value;name=$match.Groups[2].Value;path=$match.Groups[3].Value}
  }
  return $rows
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1' -or (AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim() -ne '28' -or (AdbChecked @('shell','am','get-current-user')).Trim() -ne '0' -or (AdbChecked @('emu','avd','name')|Select-Object -First 1).Trim() -ne 'p2e_settings_api28'){throw 'Named owned Android9/user0 emulator required.'}
$before=PermissionSnapshot
foreach($state in $before.Values){if($state.granted -or $state.flags){throw 'Existing grant/choice must remain untouched; use a fresh fixture.'}}
AssertDisposableData
$originalMedia=@(MediaRows)
$driver=$null;$prepared=$false;$passed=$false;$imageVerified=$false;$imageRemoved=$false;$packageReset=$false;$afterTest=$null;$restored=$null;$choices=$null;$result=$null
Push-Location $projectRoot
try {
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence 'phase03-legacy-gallery-product-build.log') 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  $prepared=$true
  $observerPath=Join-Path $evidence 'phase03-legacy-gallery-observer.json'
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$observerPath,$evidence,$runId -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$outputPath,$folder,$nonce)
    $ErrorActionPreference='Stop'
    $events=@();$ready=$false;$deniedNoImage=$false;$armed=$false
    function Native([string[]]$Arguments){$r=& $testAdb -s $testDevice @Arguments 2>&1;if($LASTEXITCODE -ne 0){throw ('Native observation/action failed: '+($Arguments -join ' ')+'; '+($r -join ' '))};return $r}
    function WaitMarker([string]$marker){
      $until=[DateTime]::UtcNow.AddMinutes(3)
      while([DateTime]::UtcNow -lt $until){if((Test-Path $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch $marker -Quiet)){return};Start-Sleep -Milliseconds 150}
      throw ('Current-run marker not observed: '+$marker)
    }
    try {
    WaitMarker ('LEGACY_GALLERY_READY_'+$nonce)
    $armed=$true
    $focus=(Native @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
    if($focus -notmatch 'ir\.mci\.mygame\.p2e/' -or $focus -match 'GrantPermissionsActivity'){throw 'QR must open without a permission prompt.'}
    $snapshot=(Native @('shell','dumpsys','package','ir.mci.mygame.p2e'))-join "`n"
    if($snapshot -match 'android.permission.(WRITE|READ)_EXTERNAL_STORAGE: granted=true'){throw 'Unexpected storage grant before Save.'}
    $ready=$true
    foreach($action in @('DENY','ALLOW')){
      WaitMarker ('LEGACY_GALLERY_'+$action+'_'+$nonce)
      $chosen=$false;$until=[DateTime]::UtcNow.AddSeconds(40)
      while([DateTime]::UtcNow -lt $until){
        $focus=(Native @('shell','dumpsys','window')|Select-String mCurrentFocus).Line
        if($focus -match 'com\.(google\.android|android)\.packageinstaller/.*GrantPermissionsActivity'){
          $remote='/data/local/tmp/mygame-legacy-gallery.xml'
          Native @('shell','uiautomator','dump',$remote)|Out-Null
          $xmlPath=Join-Path $folder ('phase03-legacy-gallery-'+$action.ToLowerInvariant()+'.xml')
          Native @('pull',$remote,$xmlPath)|Out-Null
          $raw=Get-Content -LiteralPath $xmlPath -Raw -Encoding utf8
          if($raw -notmatch '(?i)MyGame' -or $raw -notmatch '(?i)(photos|media|files)'){throw 'Observed prompt must identify this app and media/storage.'}
          [xml]$tree=$raw
          $id=if($action -eq 'DENY'){'permission_deny_button'}else{'permission_allow_button'}
          $nodes=@($tree.SelectNodes('//node')|Where-Object {$_.'resource-id' -match (':id/'+$id+'$') -and $_.enabled -eq 'true' -and $_.clickable -eq 'true' -and $_.package -match '^com\.(google\.android|android)\.packageinstaller$'})
          if($nodes.Count -ne 1 -or $nodes[0].text -ne $action){throw 'One exact observed native Deny/Allow control required.'}
          $bounds=[regex]::Match($nodes[0].bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
          if(-not $bounds.Success){throw 'Observed bounds unavailable.'}
          Native @('shell','screencap','-p','/data/local/tmp/mygame-legacy-gallery.png')|Out-Null
          Native @('pull','/data/local/tmp/mygame-legacy-gallery.png',(Join-Path $folder ('phase03-legacy-gallery-'+$action.ToLowerInvariant()+'.png')))|Out-Null
          $x=[int](([int]$bounds.Groups[1].Value+[int]$bounds.Groups[3].Value)/2)
          $y=[int](([int]$bounds.Groups[2].Value+[int]$bounds.Groups[4].Value)/2)
          Native @('shell','input','tap',"$x","$y")|Out-Null
          $events+=@{action=$action;bounds=$nodes[0].bounds;resourceId=$nodes[0].'resource-id';observedPackage=$nodes[0].package;dontAskAgainChanged=$false}
          $chosen=$true;break
        }
        Start-Sleep -Milliseconds 150
      }
      if(-not $chosen){throw ('No current native storage prompt for '+$action)}
      if($action -eq 'DENY'){
        WaitMarker ('LEGACY_GALLERY_DENIED_'+$nonce)
        $rows=Native @('shell','content','query','--uri','content://media/external/images/media','--projection','_id:_display_name')
        # This fixture requires no pre-existing app-generated Gallery entries.
        if(($rows-join "`n") -match 'My-Game-Invite-'){throw 'An image appeared after denial.'}
        $deniedNoImage=$true
      }
    }
    @{runId=$nonce;openedWithoutPromptOrGrant=$ready;denialCreatedNoImage=$deniedNoImage;actions=$events}|ConvertTo-Json -Depth 5|Set-Content $outputPath -Encoding utf8
    } catch {
      @{runId=$nonce;observerFailed=$true;reason=$_.Exception.Message;actions=$events}|ConvertTo-Json -Depth 5|Set-Content $outputPath -Encoding utf8
      # Retire only the currently armed diagnostic host so its waiting test
      # returns to the runner's ordinary-APK/permission cleanup.
      if($armed){& $testAdb -s $testDevice shell am force-stop ir.mci.mygame.p2e|Out-Null}
      throw
    }
  }
  if($originalMedia.Count -ne 0){throw 'This fresh Gallery fixture requires no existing app-generated images.'}
  # Observe the official runner as a child process so an already failed native
  # observer cannot leave Flutter waiting indefinitely for a debug connection.
  $nativeErrorLog=Join-Path $evidence 'phase03-legacy-gallery-native-stderr.log'
  $nativeArgs=@('drive','--driver=test_driver/settings_legacy_gallery_driver.dart','--target=integration_test/settings_phase03_legacy_gallery_test.dart','-d',$Device,'--no-pub','--keep-app-running',('--dart-define=SETTINGS_LEGACY_GALLERY_RUN='+$runId))
  $flutter=(Get-Command flutter -ErrorAction Stop).Source
  $nativeProcess=Start-Process -FilePath $flutter -ArgumentList $nativeArgs -WorkingDirectory $projectRoot -WindowStyle Hidden -RedirectStandardOutput $nativeLog -RedirectStandardError $nativeErrorLog -PassThru
  $observerTerminatedRunner=$false
  while(-not $nativeProcess.HasExited){
    if($driver.State -in @('Failed','Stopped')){
      $owned=Get-CimInstance Win32_Process -Filter ('ProcessId='+$nativeProcess.Id)
      if($null -eq $owned -or $owned.CommandLine -notlike ('*SETTINGS_LEGACY_GALLERY_RUN='+$runId+'*') -or $owned.CommandLine -notlike '*settings_phase03_legacy_gallery_test.dart*'){throw 'Failed-runner process identity changed; termination refused.'}
      $nativeProcess.Kill($true)
      $observerTerminatedRunner=$true
      break
    }
    Start-Sleep -Milliseconds 200
    $nativeProcess.Refresh()
  }
  $nativeProcess.WaitForExit()
  $nativeExit=$nativeProcess.ExitCode
  if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5|Out-Null}
  if(Test-Path $observerPath){$choices=Get-Content $observerPath -Raw|ConvertFrom-Json}
  $resultPath=Join-Path $evidence 'phase03-legacy-gallery-driver.json'
  if(Test-Path $resultPath){$result=Get-Content $resultPath -Raw|ConvertFrom-Json}
  $passed=$nativeExit -eq 0 -and $driver.State -eq 'Completed' -and $null -ne $choices -and $choices.runId -eq $runId -and $null -ne $result -and $result.runId -eq $runId -and $choices.actions.Count -eq 2
  if($passed){
    $newMedia=@(MediaRows|Where-Object {$_.id -notin @($originalMedia.id)})
    if($newMedia.Count -ne 1){throw 'Save must create exactly one new fixture image.'}
    $created=$newMedia[0]
    $local=Join-Path $evidence 'phase03-legacy-gallery-saved.png'
    AdbChecked @('pull',$created.path,$local)|Out-Null
    $savedHash=(Get-FileHash -LiteralPath $local -Algorithm SHA256).Hash.ToLowerInvariant()
    if($savedHash -ne $result.expectedPngSha256 -or (Get-Item $local).Length -ne $result.expectedPngBytes){throw 'Saved image differs from the authenticated server PNG.'}
    $imageVerified=$true
    AdbChecked @('shell','content','delete','--uri',('content://media/external/images/media/'+$created.id))|Out-Null
    if(@(MediaRows).Count -ne $originalMedia.Count){throw 'Fixture Gallery cleanup mismatch.'}
    AdbChecked @('shell','test','!','-e',$created.path)|Out-Null
    $imageRemoved=$true
  }
} finally {
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction Continue|Out-Null;Remove-Job $driver}
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package)|Out-Null
    AdbChecked @('install','-r',$ordinary)|Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $afterTest=PermissionSnapshot
    foreach($entry in $afterTest.Values){if($entry.flags -match '(?i)POLICY_FIXED|SYSTEM_FIXED' -or @($entry.flags -split '\|'|Where-Object {$_ -and $_ -notin @('USER_SET','USER_FIXED')}).Count){throw 'Unowned permission flags changed; reset refused.'}}
    if(@($before.Keys|Where-Object {$before[$_].granted -ne $afterTest[$_].granted -or $before[$_].flags -ne $afterTest[$_].flags}).Count -gt 0){
      AssertDisposableData
      AdbChecked @('uninstall',$package)|Out-Null
      AdbChecked @('install',$ordinary)|Out-Null
      $packageReset=$true
    }
    $restored=PermissionSnapshot
    foreach($key in $before.Keys){if($restored[$key].granted -ne $before[$key].granted -or $restored[$key].flags -ne $before[$key].flags){throw 'Permission restoration mismatch.'}}
    $installed=((AdbChecked @('shell','pm','path',$package))-replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
    $hostHash=(Get-FileHash $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed))-split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    $passed=$passed -and $imageVerified -and $imageRemoved
    [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;device=$Device;api=28;nativeScenarioPassed=$passed;observer=$choices;driver=$result;observerTerminatedOwnFailedRunner=$observerTerminatedRunner;savedPngMatchesServer=$imageVerified;ownedMediaRemoved=$imageRemoved;originalMediaCount=$originalMedia.Count;legacyDisposablePackageReset=$packageReset;automaticFrameworkUninstallEnabled=$false;before=$before;afterTest=$afterTest;restored=$restored;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;qrCameraDecodeVerified=$false;iosVerified=$false;phaseGate='IN_PROGRESS'}|ConvertTo-Json -Depth 9|Set-Content (Join-Path $evidence 'phase03-legacy-gallery-verdict.json') -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native legacy Gallery scenario did not pass; inspect retained evidence.'}
'Android9 on-demand storage Deny/Allow and exact server-PNG save passed; own media/permissions/APK restored.'
