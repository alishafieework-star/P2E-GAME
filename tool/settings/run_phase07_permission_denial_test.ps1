param([string]$Device='emulator-5554', [string]$EvidenceName='phase07-permission-denial',
  [ValidateRange(0,99)][int]$ExpectedApi=0)
# D-294: native Android test fixture, not Windows UI automation or a product path.
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
if($EvidenceName -notmatch '^phase07-[a-z0-9-]+$'){throw 'Bounded phase07 evidence name required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-07'
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$name=$EvidenceName
. (Join-Path $PSScriptRoot 'location_permission_snapshot.ps1')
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
      $state=ReadSettingsLocationPermission $dump $permission $actualApi
      if($null -eq $state){break}
      $result[$permission]=$state
    }
    if($result.Count -eq 2){return $result}
    Start-Sleep -Milliseconds 250
  }
  throw 'Runtime permission metadata unavailable.'
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Physical devices are refused.'}
$actualApi=[int](AdbChecked @('shell','getprop','ro.build.version.sdk')).Trim()
if($ExpectedApi -ne 0 -and $actualApi -ne $ExpectedApi){throw 'Expected API does not match actual device; no mutation performed.'}
$androidRelease=(AdbChecked @('shell','getprop','ro.build.version.release')).Trim()
function AssertLegacyDisposableData {
  $items=@(((AdbChecked @('shell','run-as',$package,'ls','-A')) -join "`n") -split '\s+' | Where-Object {$_})
  if(@($items | Where-Object {$_ -notin @('app_flutter','cache','code_cache','files')}).Count){throw 'Configured app data; legacy package cleanup refused.'}
  if($items -contains 'files'){
    $files=@(((AdbChecked @('shell','run-as',$package,'ls','-A','files')) -join "`n") -split '\s+' | Where-Object {$_})
    if(@($files | Where-Object {$_ -ne 'profileInstalled'}).Count){throw 'User files present; legacy cleanup refused.'}
  }
  if($items -contains 'app_flutter'){
    $assets=@(((AdbChecked @('shell','run-as',$package,'ls','-A','app_flutter')) -join "`n") -split '\s+' | Where-Object {$_})
    if(@($assets | Where-Object {$_ -ne 'flutter_assets' -and $_ -notmatch '^res_timestamp-\d+-\d+$'}).Count){throw 'Unknown Flutter data; legacy cleanup refused.'}
  }
  foreach($directory in @('cache','code_cache')){
    if($items -contains $directory){if(((AdbChecked @('shell','run-as',$package,'ls','-A',$directory)) -join "`n").Trim()){throw 'Nonempty cache; legacy cleanup refused.'}}
  }
}
if($actualApi -eq 28){
  if((AdbChecked @('shell','am','get-current-user')).Trim() -ne '0'){throw 'Legacy fixture requires user0.'}
  $avd=(AdbChecked @('emu','avd','name') | Select-Object -First 1).Trim()
  if($avd -ne 'p2e_settings_api28'){throw 'Only the named owned legacy AVD permits disposable cleanup.'}
}
Push-Location $projectRoot
$before=$null;$driver=$null;$prepared=$false;$passed=$false;$legacyPackageReset=$false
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
  if($actualApi -eq 28){
    AssertLegacyDisposableData
    $allowed=(AdbChecked @('shell','settings','get','secure','location_providers_allowed')).Trim()
    if($allowed -notmatch '(^|,)(gps|network)(,|$)'){throw 'Legacy location provider configuration must already be enabled.'}
  }elseif((AdbChecked @('shell','cmd','location','is-location-enabled')).Trim() -ne 'true'){throw 'Location services must already be enabled; this runner does not change them.'}
  $before | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $evidence ($name+'-before.json')) -Encoding utf8
  $prepared=$true
  # No pre-grant/revoke, AppOps, GPS fix, Chrome or platform settings operation.
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$driverPath,$evidence,$name,$runId,$actualApi -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$verdictPath,$evidenceDir,$evidenceName,$run,$api)
    $ErrorActionPreference='Stop'
    $events=@()
    $armed=$false
    $nativePackage=if($api -eq 28){'(com\.google\.android\.packageinstaller|com\.android\.packageinstaller)'}else{'(com\.google\.android\.permissioncontroller|com\.android\.permissioncontroller)'}
    function Native([string[]]$Arguments){
      $output=& $testAdb -s $testDevice @Arguments 2>&1
      if($LASTEXITCODE -ne 0){throw ('Native observation/input failed: '+($Arguments -join ' '))}
      return $output
    }
    try{
      foreach($sequence in @(1,2)){
        $deadline=[DateTime]::UtcNow.AddMinutes(3)
        $chosen=$false
        while([DateTime]::UtcNow -lt $deadline){
          if((Test-Path $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch ('LOCATION_DENIAL_REQUEST_'+$run+'_'+$sequence) -Quiet)){
            $armed=$true
            $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
            if($focus -match $nativePackage -and $focus -match 'GrantPermissionsActivity'){
              $remote='/data/local/tmp/mygame-location-denial.xml'
              Native @('shell','uiautomator','dump',$remote) | Out-Null
              $xmlPath=Join-Path $evidenceDir ($evidenceName+'-prompt-'+$sequence+'.xml')
              Native @('pull',$remote,$xmlPath) | Out-Null
              # adb XML is UTF-8; avoid a background shell's console code page
              # changing the typographic apostrophe in the observed OS label.
              $raw=Get-Content -LiteralPath $xmlPath -Raw -Encoding utf8
              if($raw -notmatch '(?i)MyGame' -or $raw -notmatch '(?i)location'){throw 'Prompt must identify this test app and location.'}
              [xml]$tree=$raw
              $nodes=@($tree.SelectNodes('//node') | Where-Object {
                $_.package -match ('^'+$nativePackage+'$') -and
                $_.'resource-id' -match ':id/permission_deny(_and_dont_ask_again)?_button$' -and
                $_.enabled -eq 'true' -and $_.clickable -eq 'true'
              })
              if($nodes.Count -ne 1){throw 'One observed native Deny control required; no guessed coordinates or alternative action.'}
              $node=$nodes[0]
              $label=$node.GetAttribute('text')
              if($label -notmatch '(?i)(don.t allow|deny|do not allow)'){throw ('Unexpected native Deny label: '+$label)}
              $bounds=[regex]::Match($node.bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
              if(-not $bounds.Success){throw 'Missing observed control bounds.'}
              $x=[int](([int]$bounds.Groups[1].Value+[int]$bounds.Groups[3].Value)/2)
              $y=[int](([int]$bounds.Groups[2].Value+[int]$bounds.Groups[4].Value)/2)
              # Capture the OS-owned dialog before this test's denial.
              $remotePng='/data/local/tmp/mygame-location-denial.png'
              Native @('shell','screencap','-p',$remotePng) | Out-Null
              Native @('pull',$remotePng,(Join-Path $evidenceDir ($evidenceName+'-prompt-'+$sequence+'.png'))) | Out-Null
              # Revalidate exact same permission Activity immediately before input.
              $focus=(Native @('shell','dumpsys','window') | Select-String 'mCurrentFocus').Line
              if($focus -notmatch $nativePackage -or $focus -notmatch 'GrantPermissionsActivity'){throw 'Native permission target changed.'}
              Native @('shell','input','tap',"$x","$y") | Out-Null
              Start-Sleep -Milliseconds 300
              $snapshot=(Native @('shell','dumpsys','package','ir.mci.mygame.p2e')) -join "`n"
              $permissions=@{}
              foreach($permission in @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){
                $m=[regex]::Match($snapshot,('android\.permission\.'+$permission+':\s*granted=(true|false),\s*flags=\[([^\]]*)\]'))
                if(-not $m.Success -or $m.Groups[1].Value -ne 'false'){throw 'Denial must not grant either location permission.'}
                $permissions[$permission]=@{granted=$false;flags=$m.Groups[2].Value.Trim()}
              }
              $events+=@{sequence=$sequence;activity='GrantPermissionsActivity';observedPackage=$node.package;observedResource=$node.'resource-id';observedText=$label;action='DENY';dontAskAgainChanged=$false;permissions=$permissions}
              Native @('shell','rm','-f',$remote,$remotePng) | Out-Null
              $chosen=$true
              break
            }
          }
          Start-Sleep -Milliseconds 250
        }
        if(-not $chosen){throw 'No matching native permission prompt before deadline.'}
      }
      @{runId=$run;events=$events;allObserved=$true;grantsIssued=$false;locationFixSupplied=$false} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
    }catch{
      @{runId=$run;events=$events;allObserved=$false;error=$_.Exception.Message} | ConvertTo-Json -Depth 8 | Set-Content $verdictPath -Encoding utf8
      # An unanswered permission window can suspend test-host VSync and prevent
      # a Dart failure from reaching Flutter. Retire only this armed native test
      # host, so the parent can restore the normal APK instead of waiting forever.
      if($armed){Native @('shell','am','force-stop','ir.mci.mygame.p2e') | Out-Null}
      throw
    }
  }
  & flutter test integration_test/settings_phase07_permission_denial_test.dart -d $Device --no-pub --no-uninstall --reporter expanded "--dart-define=SETTINGS_PERMISSION_DENIAL_RUN=$runId" > $nativeLog 2>&1
  $passed=$LASTEXITCODE -eq 0
  if($driver.State -eq 'Running'){Wait-Job $driver -Timeout 5 | Out-Null}
  $choices=if(Test-Path $driverPath){Get-Content $driverPath -Raw | ConvertFrom-Json}else{$null}
  $passed=$passed -and $null -ne $choices -and $choices.runId -eq $runId -and $choices.allObserved -and $choices.events.Count -eq 2
}finally{
  if($null -ne $driver){if($driver.State -eq 'Running'){Stop-Job $driver};Receive-Job $driver -ErrorAction SilentlyContinue | Out-Null;Remove-Job $driver}
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    AdbChecked @('install','-r',$ordinary) | Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $afterTest=PermissionSnapshot
    foreach($permission in $before.Keys){
      if($afterTest[$permission].granted){throw 'Unexpected grant after denial test; refusing to infer safe restoration.'}
      $unownedFlags=(($afterTest[$permission].flags -split '\|' | Where-Object {$_ -notin @('USER_SET','USER_FIXED')} | Sort-Object) -join '|')
      if($unownedFlags -ne $before[$permission].flags){throw 'Unrelated permission flags changed; refusing to overwrite them.'}
      # API28 has no per-flag shell command; never invoke a global reset.
      if($actualApi -ne 28){AdbChecked @('shell','pm','clear-permission-flags',$package,('android.permission.'+$permission),'user-set','user-fixed') | Out-Null}
    }
    if($actualApi -eq 28 -and @($before.Keys | Where-Object {$afterTest[$_].flags -ne $before[$_].flags}).Count -gt 0){
      AssertLegacyDisposableData
      AdbChecked @('uninstall',$package) | Out-Null
      AdbChecked @('install',$ordinary) | Out-Null
      $legacyPackageReset=$true
    }
    $restored=PermissionSnapshot
    foreach($permission in $before.Keys){
      if($restored[$permission].granted -ne $before[$permission].granted -or $restored[$permission].flags -ne $before[$permission].flags){throw 'Runtime permission restoration mismatch.'}
    }
    $installed=((AdbChecked @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected installed APK path.'}
    $hostHash=(Get-FileHash $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK hash mismatch.'}
    $recordedDriver=if(Test-Path $driverPath){Get-Content $driverPath -Raw | ConvertFrom-Json}else{$null}
    $recordedChoices=if($null -ne $recordedDriver -and $recordedDriver.runId -eq $runId){@($recordedDriver.events).Count}else{0}
    [ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');nativeScenarioPassed=$passed;device=$Device;androidApi=$actualApi;androidRelease=$androidRelease;expectedApi=$ExpectedApi;legacyDisposablePackageReset=$legacyPackageReset;automaticFrameworkUninstallEnabled=$false;before=$before;afterTest=$afterTest;restored=$restored;permissionRestorationPassed=$true;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;foregroundStartedAfterRestore=$false;expectedPermissionChoices='two observed DENY controls; no grant or location fix';recordedDenyChoices=$recordedChoices;fixture='owned unconfigured Android emulator only';phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 7 | Set-Content (Join-Path $evidence ($name+'-verdict.json')) -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native denial verification failed; inspect retained evidence.'}
'Actual repeated Android denial and Manual/HTTP return passed; original permissions/flags/APK restored.'
