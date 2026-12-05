param([string]$LogPath = 'docs/reports/setting/evidence/phase-05/phase05-password-native-final.log')
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location -LiteralPath $projectRoot
$deadline = (Get-Date).AddMinutes(4)
$injected = $false
$allowed = $false
$runtimeFolder = Join-Path $projectRoot 'docs/reports/setting/evidence/phase-05/runtime/android'
New-Item -ItemType Directory -Path $runtimeFolder -Force | Out-Null
while ((Get-Date) -lt $deadline) {
  $log = if (Test-Path -LiteralPath $LogPath) { Get-Content -LiteralPath $LogPath -Raw } else { '' }
  if ($log -match 'Native Phone SMS autofill observed') { Write-Output 'Observed native SMS autofill after system consent.'; exit 0 }
  if ($log -match 'Some tests failed|All tests passed') { Write-Output 'Native runner finished without observed SMS autofill.'; exit 1 }
  if (!$injected -and $log -match 'PHASE05_NATIVE_SMS_READY') {
    & adb -s emulator-5554 emu sms send +9810000001950 'MyGame code: P12345'
    if ($LASTEXITCODE -ne 0) { throw 'Unable to inject development-only emulator SMS.' }
    $injected = $true
    Write-Output 'Injected development-only emulator SMS.'
  }
  if ($injected -and !$allowed) {
    $activity = & adb -s emulator-5554 shell dumpsys activity activities
    if (($activity | Select-String 'topResumedActivity=.*com.google.android.gms/.auth.api.phone.ui.UserConsentPromptActivity')) {
      $dump = & adb -s emulator-5554 shell uiautomator dump /sdcard/mygame-phase05-sms.xml
      if (($dump -join ' ') -notmatch 'dumped to:') { continue }
      $uiPath = Join-Path $projectRoot '.dart_tool/settings-phase05-sms.xml'
      & adb -s emulator-5554 pull /sdcard/mygame-phase05-sms.xml $uiPath | Out-Null
      if ($LASTEXITCODE -ne 0) { throw 'Unable to read native consent hierarchy.' }
      [xml]$ui = Get-Content -LiteralPath $uiPath -Raw
      $button = $ui.SelectNodes('//node') | Where-Object { $_.text -eq 'Allow' -and $_.clickable -eq 'true' } | Select-Object -First 1
      if ($null -ne $button -and $button.bounds -match '^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$') {
        $tapX = [int](([int]$Matches[1]+[int]$Matches[3])/2)
        $tapY = [int](([int]$Matches[2]+[int]$Matches[4])/2)
        & adb -s emulator-5554 shell screencap -p /sdcard/mygame-phase05-sms.png
        & adb -s emulator-5554 pull /sdcard/mygame-phase05-sms.png (Join-Path $runtimeFolder 'phase05-sms-consent.png') | Out-Null
        Copy-Item -LiteralPath $uiPath -Destination (Join-Path $runtimeFolder 'phase05-sms-consent.xml')
        & adb -s emulator-5554 shell input tap $tapX $tapY
        $allowed = $true
        Write-Output 'Allowed the one-message system consent for the development SMS.'
      }
    }
  }
  Start-Sleep -Milliseconds 500
}
throw 'Native SMS probe timed out; no phase acceptance is implied.'
