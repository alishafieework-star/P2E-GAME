param(
  [string]$Repository = (Resolve-Path (Join-Path $PSScriptRoot '../../../../..')).Path,
  [string]$RunnerSource = 'direct_widget_tests.dart.source.txt',
  [string]$RunName = 'headless-current'
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $Repository
$repairScratch = Join-Path $Repository '.dart_tool/mission-repair'
$repairEvidence = $PSScriptRoot
$repairSdk = Join-Path $Repository '.dart_tool/flutter-sdk'
$repairEngine = Join-Path $repairSdk 'bin/cache/artifacts/engine/windows-x64'
$repairAssets = Join-Path $Repository 'build/unit_test_assets'
if (!(Test-Path -LiteralPath (Join-Path $repairAssets 'FontManifest.json'))) {
  throw 'The normal product test asset bundle is required. Run Flutter test asset preparation first.'
}
New-Item -ItemType Directory -Force -Path $repairScratch | Out-Null
foreach ($repairName in @('direct_widget_tests','capture_sponsored','capture_hub','capture_mission_tour')) {
  Copy-Item -LiteralPath (Join-Path $repairEvidence "$repairName.dart.source.txt") -Destination (Join-Path $repairScratch "$repairName.dart")
}
if ($RunnerSource -ne 'direct_widget_tests.dart.source.txt') {
  Copy-Item -LiteralPath (Join-Path $repairEvidence $RunnerSource) -Destination (Join-Path $repairScratch 'direct_widget_tests.dart')
}
$env:APPDATA = Join-Path $repairScratch 'appdata'
$env:TEMP = Join-Path $repairScratch 'temp'
$env:TMP = $env:TEMP
$env:CI = 'true'
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$repairKernel = Join-Path $repairScratch 'direct_widget_tests.dill'
$repairCompileLog = Join-Path $repairEvidence 'direct-tests-compile.log'
& (Join-Path $repairSdk 'bin/cache/dart-sdk/bin/dartaotruntime.exe') (Join-Path $repairEngine 'frontend_server_aot.dart.snapshot') --sdk-root (Join-Path $repairSdk 'bin/cache/artifacts/engine/common/flutter_patched_sdk') --target=flutter --packages=.dart_tool/package_config.json "--output-dill=$repairKernel" (Join-Path $repairScratch 'direct_widget_tests.dart') *> $repairCompileLog
if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $repairCompileLog -Pattern 'Error:' -Quiet)) {
  throw "Headless verification compilation failed: $repairCompileLog"
}
$env:FLUTTER_TEST = 'true'
$repairRunLog = Join-Path $repairEvidence "$RunName.log"
& (Join-Path $repairEngine 'flutter_tester.exe') --disable-vm-service "--icu-data-file-path=$repairEngine/icudtl.dat" --enable-checked-mode --verify-entry-points --enable-software-rendering --skia-deterministic-rendering --non-interactive --use-test-fonts --disable-asset-fonts "--packages=$Repository/.dart_tool/package_config.json" "--flutter-assets-dir=$repairAssets" $repairKernel *> $repairRunLog
$repairEngineExit = $LASTEXITCODE
$repairResult = Get-Content -LiteralPath $repairRunLog -Raw
$repairSummary = [regex]::Match($repairResult, 'DIRECT_FLUTTER_TESTS passed=(\d+) failed=0')
if ($repairEngineExit -ne 0 -or !$repairSummary.Success -or $repairResult -match '(?m)Unhandled exception|^FAIL |^ERROR ') {
  throw "Headless verification did not pass: $repairRunLog"
}
$repairPassCount = [int]$repairSummary.Groups[1].Value
if ($repairPassCount -eq 0) { throw 'No tests executed.' }
Write-Output "Headless Flutter verification passed: $repairPassCount tests. Android APK/Profile acceptance remains open."
