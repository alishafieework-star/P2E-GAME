param([switch]$IsolateRunner, [switch]$RootOnly, [string]$DeviceId)
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsRun = Join-Path $settingsRepository ('docs/reports/setting/evidence/phase-02/runs/' + [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ'))
New-Item -ItemType Directory -Path $settingsRun -Force | Out-Null
$settingsSdk = Join-Path $settingsRepository '.dart_tool/settings-flutter-sdk'
$settingsDart = Join-Path $settingsSdk 'bin/cache/dart-sdk/bin/dart.exe'
$settingsFlutter = Join-Path $settingsSdk 'bin/cache/flutter_tools.snapshot'
$env:APPDATA = Join-Path $settingsRepository 'build/settings-tool-state/roaming'
$env:PUB_CACHE = Join-Path $settingsRepository '.dart_tool/settings-pub-cache'
$env:FLUTTER_ROOT = $settingsSdk
$settingsResults = [Collections.Generic.List[object]]::new()
function Invoke-PhaseCheck([string]$Name, [string]$Directory, [string[]]$Arguments) {
  $log = Join-Path $settingsRun ($Name + '.log')
  $started = [DateTime]::UtcNow
  Push-Location (Join-Path $settingsRepository $Directory)
  try {
    & $settingsDart @Arguments *> $log
    $result = $LASTEXITCODE
  } finally { Pop-Location }
  $settingsResults.Add(@{ name=$Name; exitCode=$result; directory=$Directory;
    arguments=$Arguments; log=$log; seconds=([DateTime]::UtcNow-$started).TotalSeconds })
  Write-Output "$Name exit=$result"
}
$settingsSourceFiles = @(foreach($settingsSourceRoot in @('lib','l10n','packages/design_system/lib','apps/design_system_viewer/lib')) {
  Get-ChildItem -LiteralPath (Join-Path $settingsRepository $settingsSourceRoot) -Recurse -File |
    Where-Object { $_.Extension -in @('.dart','.arb') } |
    ForEach-Object { $_.FullName.Substring($settingsRepository.Length + 1) }
})
$settingsHashes = @($settingsSourceFiles | ForEach-Object {
  @{ path=$_; sha256=(Get-FileHash -LiteralPath (Join-Path $settingsRepository $_) -Algorithm SHA256).Hash }
})
$settingsHashes | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $settingsRun 'source-hashes-before.json') -Encoding utf8
$settingsApps = @(@{name='root';dir='.'})
if(-not $RootOnly) { $settingsApps += @(@{name='ds';dir='packages/design_system'}, @{name='viewer';dir='apps/design_system_viewer'}) }
foreach ($app in $settingsApps) {
  Invoke-PhaseCheck "analyze-$($app.name)" $app.dir @($settingsFlutter,'--no-version-check','--suppress-analytics','analyze','--no-pub')
  $settingsTestArgs = @($settingsFlutter,'--no-version-check','--suppress-analytics','test','--no-pub','--reporter','expanded')
  if ($IsolateRunner) { $settingsTestArgs += '--experimental-faster-testing' }
  Invoke-PhaseCheck "test-$($app.name)" $app.dir $settingsTestArgs
}
if($DeviceId -eq 'auto') {
  $settingsAdb = if($env:ANDROID_HOME) {Join-Path $env:ANDROID_HOME 'platform-tools/adb.exe'} else {'adb.exe'}
  $settingsDeviceOutput = & $settingsAdb devices 2>&1
  $settingsDeviceOutput | Set-Content -LiteralPath (Join-Path $settingsRun 'device-discovery.log') -Encoding utf8
  $settingsAttached = @($settingsDeviceOutput | ForEach-Object { if("$_" -match '^(\S+)\s+device\s*$') {$Matches[1]} })
  if($settingsAttached.Count -eq 1) { $DeviceId = $settingsAttached[0] } else {
    $DeviceId = ''
    Write-Output 'Native device check NOT_RUN: connect exactly one authorized Android device/emulator or supply -DeviceId explicitly.'
  }
}
if($DeviceId) {
  Invoke-PhaseCheck 'native-device' '.' @($settingsFlutter,'--no-version-check','--suppress-analytics','test','--no-pub','integration_test/settings_phase02_native_cleanup_test.dart','-d',$DeviceId,'--reporter','expanded')
}
Push-Location $settingsRepository
try {
  if ($IsolateRunner) {
    $settingsRunnerFiles = @('build/isolate_spawning_tester/child_test_isolate_spawner.dart','build/isolate_spawning_tester/root_test_isolate_spawner.dart','packages/design_system/build/isolate_spawning_tester/child_test_isolate_spawner.dart','packages/design_system/build/isolate_spawning_tester/root_test_isolate_spawner.dart','apps/design_system_viewer/build/isolate_spawning_tester/child_test_isolate_spawner.dart','apps/design_system_viewer/build/isolate_spawning_tester/root_test_isolate_spawner.dart') | Where-Object { Test-Path -LiteralPath $_ }
    & $settingsDart format @settingsRunnerFiles *> (Join-Path $settingsRun 'format-test-runner.log')
  }
  Invoke-PhaseCheck 'format' '.' @('format','--output=none','--set-exit-if-changed','.')
  Invoke-PhaseCheck 'architecture' '.' @('tool/check_architecture.dart')
  Invoke-PhaseCheck 'agent-sync' '.' @('tool/agents/sync_agent_files.dart','--check')
  $settingsChanged = @($settingsHashes | Where-Object { (Get-FileHash -LiteralPath (Join-Path $settingsRepository $_.path) -Algorithm SHA256).Hash -ne $_.sha256 })
  $settingsFailed = @($settingsResults | Where-Object exitCode -ne 0)
  @{ runner=$(if($IsolateRunner){'isolate-channel'}else{'ordinary'}); rootOnly=[bool]$RootOnly; checks=$settingsResults;
    deviceRequested=[bool]$DeviceId; changedRuntimeSources=$settingsChanged; allChecksPassed=($settingsFailed.Count -eq 0 -and $settingsChanged.Count -eq 0);
    verdict='AUTOMATED_EVIDENCE_ONLY_REQUIRES_SOURCE_VISUAL_FUNCTIONAL_DEVICE_REVIEW' } |
    ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $settingsRun 'results.json') -Encoding utf8
  Write-Output "Evidence: $settingsRun"
} finally { Pop-Location }
