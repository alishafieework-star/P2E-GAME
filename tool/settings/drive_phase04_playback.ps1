param([string]$Device = 'emulator-5554')
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$evidence = Join-Path $projectRoot 'docs/reports/setting/evidence/phase-04'
$nativeLog = Join-Path $evidence 'phase04-playback-native.log'
$driverLog = Join-Path $evidence 'phase04-playback-native-driver.log'
function Wait-PlaybackMarker([string]$marker) {
  $deadline = [DateTime]::UtcNow.AddMinutes(4)
  while ([DateTime]::UtcNow -lt $deadline) {
    if ((Test-Path -LiteralPath $nativeLog) -and (Select-String -LiteralPath $nativeLog -SimpleMatch "PLAYBACK_STEP $marker" -Quiet)) { return }
    Start-Sleep -Milliseconds 250
  }
  throw "No native playback marker: $marker"
}
function Invoke-PlaybackAdb([string[]]$Arguments) {
  $result = & adb -s $Device @Arguments 2>&1
  if ($LASTEXITCODE -ne 0) { throw ($result | Out-String) }
  $result | Add-Content -LiteralPath $driverLog
}
'Isolated native playback driver; changes emulator ringer mode and returns to product Activity.' | Set-Content -LiteralPath $driverLog
try {
  Wait-PlaybackMarker 'SILENT'
  'Ringer VIBRATE' | Add-Content -LiteralPath $driverLog
  Invoke-PlaybackAdb @('shell','cmd','audio','set-ringer-mode','VIBRATE')
  Wait-PlaybackMarker 'NORMAL'
  Invoke-PlaybackAdb @('shell','cmd','audio','set-ringer-mode','NORMAL')
  foreach ($step in @('BACKGROUND_OFF','BACKGROUND_ON')) {
    Wait-PlaybackMarker $step
    $step | Add-Content -LiteralPath $driverLog
    Invoke-PlaybackAdb @('shell','input','keyevent','KEYCODE_HOME')
    Start-Sleep -Seconds 2
    Invoke-PlaybackAdb @('shell','dumpsys','activity','activities')
    if ($step -eq 'BACKGROUND_ON') { Invoke-PlaybackAdb @('shell','dumpsys','media.audio_flinger') }
    Start-Sleep -Seconds 2
    Invoke-PlaybackAdb @('shell','am','start','-n','ir.mci.mygame.p2e/.MainActivity')
  }
} finally {
  Invoke-PlaybackAdb @('shell','cmd','audio','set-ringer-mode','NORMAL')
  Invoke-PlaybackAdb @('shell','am','start','-n','ir.mci.mygame.p2e/.MainActivity')
}
'Native playback driver completed.'
