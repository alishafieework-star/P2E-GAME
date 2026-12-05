param([string]$Device='emulator-5554')
$ErrorActionPreference='Stop'
if($Device -notmatch '^emulator-\d+$'){throw 'Owned emulator required.'}
$projectRoot=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$adb='D:/Android/sdk/platform-tools/adb.exe'
$package='ir.mci.mygame.p2e'
$evidence=Join-Path $projectRoot 'docs/reports/setting/evidence/phase-06'
$nativeLog=Join-Path $evidence 'phase06-link-browser-native.log'
$driverLog=Join-Path $evidence 'phase06-link-browser-driver.json'
$apk=Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-debug.apk'
$ordinary=Join-Path $projectRoot 'build/product-verification/phase06-link-browser-ordinary.apk'
$runId=[guid]::NewGuid().ToString('N')
function AdbChecked([string[]]$Arguments){
  $output=& $adb -s $Device @Arguments 2>&1
  if($LASTEXITCODE -ne 0){throw ('Android command failed: '+($Arguments -join ' '))}
  return $output
}
if((AdbChecked @('shell','getprop','ro.kernel.qemu')).Trim() -ne '1'){throw 'Target is not an emulator.'}
Push-Location $projectRoot
$prepared=$false;$passed=$false;$driver=$null;$driverResult=$null
try{
  # No browser profile reset, flag/pref bypass, credentials or OS permissions.
  & flutter build apk --debug --no-pub --target=lib/main.dart --dart-define=BACKEND_MODE=fake > (Join-Path $evidence 'phase06-link-browser-product-build.log') 2>&1
  if($LASTEXITCODE -ne 0){throw 'Ordinary product build failed.'}
  Copy-Item -LiteralPath $apk -Destination $ordinary -Force
  $prepared=$true
  Set-Content -LiteralPath $nativeLog -Value '' -Encoding utf8
  $driver=Start-Job -ArgumentList $adb,$Device,$nativeLog,$driverLog,$evidence,$runId -ScriptBlock {
    param($testAdb,$testDevice,$testLog,$verdictPath,$folder,$nonce)
    $actions=@()
    foreach($scenario in @('approve','cancel','close')){
      $deadline=[DateTime]::UtcNow.AddMinutes(4)
      $observed=$false
      while([DateTime]::UtcNow -lt $deadline){
        if((Test-Path -LiteralPath $testLog) -and (Select-String -LiteralPath $testLog -SimpleMatch ('NATIVE_LINK_BROWSER_OPENED_'+$scenario+'_'+$nonce) -Quiet)){
          $activities=(& $testAdb -s $testDevice shell dumpsys activity activities) -join "`n"
          if($activities -match 'topResumedActivity[^\r\n]*com\.android\.chrome/[^\s}]*CustomTabActivity'){
            $remote='/data/local/tmp/mygame-link-browser.xml'
            $local=Join-Path $folder ('phase06-link-browser-'+$scenario+'.xml')
            & $testAdb -s $testDevice shell uiautomator dump $remote | Out-Null
            if($LASTEXITCODE -ne 0){throw 'Browser UI dump failed.'}
            & $testAdb -s $testDevice pull $remote $local | Out-Null
            if($LASTEXITCODE -ne 0){throw 'Browser UI read failed.'}
            [xml]$ui=Get-Content -LiteralPath $local -Raw -Encoding utf8
            $nodes=@($ui.SelectNodes('//node'))
            $heading=@($nodes | Where-Object {$_.text -eq 'Development connection test'})
            $label=if($scenario -eq 'cancel'){'Cancel'}else{'Approve test connection'}
            $button=@($nodes | Where-Object {$_.text -eq $label -and $_.clickable -eq 'true' -and $_.enabled -eq 'true'})
            # Opaque test tickets are unnecessary in retained structural evidence.
            $redacted=(Get-Content -LiteralPath $local -Raw -Encoding utf8) -replace '(op|ticket)=[a-f0-9]{64}','$1=REDACTED_TEST_VALUE'
            Set-Content -LiteralPath $local -Value $redacted -Encoding utf8
            if($heading.Count -eq 1 -and $button.Count -eq 1){
              $observed=$true
              $bounds=[regex]::Match($button[0].bounds,'^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$')
              if(-not $bounds.Success){throw 'Observed button bounds unavailable.'}
              $remoteImage='/data/local/tmp/mygame-link-browser.png'
              & $testAdb -s $testDevice shell screencap -p $remoteImage
              if($LASTEXITCODE -ne 0){throw 'Browser screenshot failed.'}
              & $testAdb -s $testDevice pull $remoteImage (Join-Path $folder ('phase06-link-browser-'+$scenario+'.png')) | Out-Null
              if($LASTEXITCODE -ne 0){throw 'Browser screenshot read failed.'}
              if($scenario -eq 'close'){
                & $testAdb -s $testDevice shell input keyevent KEYCODE_BACK | Out-Null
                $action='native Back on observed owned Custom Tab'
              }else{
                $x=[int](([int]$bounds.Groups[1].Value+[int]$bounds.Groups[3].Value)/2)
                $y=[int](([int]$bounds.Groups[2].Value+[int]$bounds.Groups[4].Value)/2)
                & $testAdb -s $testDevice shell input tap $x $y | Out-Null
                $action=$label
              }
              if($LASTEXITCODE -ne 0){throw 'Observed browser action failed.'}
              $actions += [ordered]@{scenario=$scenario;runId=$nonce;nativeTabShown=$true;actualCustomTabContentObserved=$true;page='Development connection test';action=$action;bounds=$button[0].bounds;time=[DateTime]::UtcNow.ToString('o');externalProviderAuthenticated=$false}
              [ordered]@{runId=$nonce;actions=$actions;allThreeObserved=($actions.Count -eq 3)} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $verdictPath -Encoding utf8
              break
            }
          }
        }
        Start-Sleep -Milliseconds 250
      }
      if(-not $observed){throw ('No verified current Custom Tab content for '+$scenario)}
    }
  }
  & flutter test integration_test/settings_phase06_link_browser_test.dart -d $Device --no-pub --reporter expanded ('--dart-define=SETTINGS_LINK_BROWSER_RUN='+$runId) > $nativeLog 2>&1
  $nativePassed=$LASTEXITCODE -eq 0
  if($driver.State -eq 'Running'){Wait-Job -Job $driver -Timeout 10 | Out-Null}
  $driverResult=if(Test-Path -LiteralPath $driverLog){Get-Content -LiteralPath $driverLog -Raw | ConvertFrom-Json}else{$null}
  $passed=$nativePassed -and $driver.State -eq 'Completed' -and $null -ne $driverResult -and $driverResult.runId -eq $runId -and $driverResult.allThreeObserved
}finally{
  if($null -ne $driver){
    if($driver.State -eq 'Running'){Stop-Job -Job $driver}
    Receive-Job -Job $driver -ErrorAction Continue | Out-Null
    Remove-Job -Job $driver
  }
  if($prepared){
    AdbChecked @('shell','am','force-stop',$package) | Out-Null
    AdbChecked @('install','-r',$ordinary) | Out-Null
    Copy-Item -LiteralPath $ordinary -Destination $apk -Force
    $installed=((AdbChecked @('shell','pm','path',$package) | Where-Object {$_ -match '^package:.*/base.apk$'} | Select-Object -First 1) -replace '^package:','').Trim()
    if($installed -notmatch '^/data/app/[a-zA-Z0-9_/.=+~-]+/base\.apk$'){throw 'Unexpected APK path.'}
    $hostHash=(Get-FileHash -LiteralPath $ordinary -Algorithm SHA256).Hash.ToLowerInvariant()
    $deviceHash=((AdbChecked @('shell','sha256sum',$installed)) -split '\s+')[0].ToLowerInvariant()
    if($hostHash -ne $deviceHash){throw 'Ordinary APK restoration mismatch.'}
    [ordered]@{date=[DateTime]::UtcNow.ToString('o');runId=$runId;nativeBrowserScenariosPassed=$passed;scenarios=3;driver=$driverResult;hostSha256=$hostHash;installedSha256=$deviceHash;integrationHostRetained=$false;browserProfileReset=$false;externalProviderAuthenticated=$false;iosVerified=$false;finalVisualAccepted=$false;phaseGate='IN_PROGRESS'} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence 'phase06-link-browser-verdict.json') -Encoding utf8
  }
  Pop-Location
}
if(-not $passed){throw 'Native browser verification did not pass; see retained evidence.'}
Write-Output 'Three native Custom Tab/mock consent scenarios passed; ordinary APK restored. No external provider or phase PASS claimed.'
