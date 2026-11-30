[CmdletBinding()]
param(
  [string]$FlutterRoot = 'D:/tools/flutter',
  [string]$EvidenceRoot,
  [switch]$FoundationOnly,
  [switch]$RepairsOnly,
  [switch]$RootGateOnly
)

# Uses the installed SDK without batch-launcher lock spinning. Normal Flutter
# cache permissions still apply. No lock, ACL, approval or security is bypassed.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
if (($FoundationOnly -and $RepairsOnly) -or ($FoundationOnly -and $RootGateOnly) -or ($RepairsOnly -and $RootGateOnly)) {
  throw 'Choose only one focused mode: -FoundationOnly, -RepairsOnly or -RootGateOnly.'
}
$settingsRepository = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsDart = Join-Path $FlutterRoot 'bin/cache/dart-sdk/bin/dart.exe'
$settingsFlutterTool = Join-Path $FlutterRoot 'bin/cache/flutter_tools.snapshot'
if (-not (Test-Path -LiteralPath $settingsDart) -or -not (Test-Path -LiteralPath $settingsFlutterTool)) {
  throw 'The installed Dart executable and Flutter tool snapshot are required.'
}
if (-not $EvidenceRoot) {
  $EvidenceRoot = Join-Path $settingsRepository 'docs/reports/setting/evidence/phase-01/runs'
}
$settingsRunId = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')
$settingsRunDirectory = Join-Path ([System.IO.Path]::GetFullPath($EvidenceRoot)) $settingsRunId
$settingsCaptureDirectory = Join-Path $settingsRunDirectory 'runtime'
New-Item -ItemType Directory -Path $settingsRunDirectory -Force | Out-Null
$settingsRecords = [System.Collections.Generic.List[object]]::new()
$settingsCodePaths = @(
  'lib/features/player_profile/src/presentation/widgets/account_menu_item.dart',
  'packages/design_system/lib/src/tokens/generated/settings_menu_item.g.dart',
  'packages/design_system/lib/src/tokens/generated/product_skin.g.dart',
  'packages/design_system/lib/src/interaction/press_action.dart',
  'packages/design_system/lib/src/tokens/generated/button_motion.g.dart',
  'packages/design_system/lib/src/icons/app_icon.dart',
  'packages/design_system/assets/icons/system/outline/person.svg',
  'packages/design_system/lib/src/theme/bundled_typography.dart',
  'test/flutter_test_config.dart',
  'test/features/player_profile/account_menu_item_test.dart',
  'test/features/player_profile/account_menu_item_capture_test.dart',
  'test/features/player_profile/account_menu_font_probe_test.dart',
  'apps/design_system_viewer/pubspec.yaml',
  'lib/app/bootstrap.dart',
  'lib/features/games/src/presentation/widgets/reel_tile.dart',
  'lib/features/games/src/presentation/widgets/studio_event_card.dart',
  'packages/design_system/lib/src/tokens/specs/button_spec.dart',
  'test/support/auth_harness.dart',
  'test/support/product_capture.dart',
  'test/app/bootstrap_test.dart',
  'test/features/missions/apps_screen_test.dart',
  'test/features/missions/campaign_screen_test.dart',
  'test/features/missions/games_screen_test.dart',
  'test/features/missions/mission_screen_test.dart',
  'test/features/missions/platform_screen_test.dart',
  'test/features/missions/quest_screen_test.dart',
  'test/features/missions/study_screen_test.dart',
  'test/app/shell_test.dart',
  'test/features/auth/figma_conformance_test.dart',
  'test/features/auth/integration_contract_test.dart',
  'test/features/auth/tap_visibility_test.dart',
  'test/features/auth/goldens/auth_primitives_goldens_test.dart',
  'test/goldens/auth_entry_goldens_test.dart',
  'test/features/home_tour_test.dart',
  'test/features/tour/games_tour_catalog_test.dart',
  'test/features/games/games_catalog_repository_test.dart',
  'test/features/games/widgets/games_component_previews_test.dart',
  'test/tool/game_catalog_test.dart',
  'test/features/shop/promo_source_capture_test.dart',
  'test/features/shop/_fidelity_capture_test.dart',
  'test/features/shop/shop_source_page_capture_test.dart',
  'test/features/shop/shop_screen_test.dart',
  'packages/design_system/test/icons/icon_library_test.dart',
  'packages/design_system/test/navigation/navigation_bar_test.dart',
  'packages/design_system/test/ui/components/app_button_test.dart',
  'tool/settings/normalize_local_package_paths.dart',
  'apps/design_system_viewer/test/collections_gallery_test.dart'
)

function Get-SettingsCodeHashes {
  foreach ($settingsCodePath in $settingsCodePaths) {
    @{path=$settingsCodePath;sha256=(Get-FileHash -LiteralPath (Join-Path $settingsRepository $settingsCodePath) -Algorithm SHA256).Hash}
  }
}

$settingsCodeBefore = @(Get-SettingsCodeHashes)
$settingsPreviousAppData = $env:APPDATA
$settingsPreviousDart = $env:DART
$settingsPreviousFlutterRoot = $env:FLUTTER_ROOT
$settingsPreviousCapture = $env:SETTINGS_CAPTURE_DIR
$settingsRunFinished = $false
$settingsActiveCheckPath = Join-Path $settingsRunDirectory 'active-check.json'

function ConvertTo-SettingsNativeArgument {
  param([string]$Value)
  # Windows native argv quoting; ProcessStartInfo does not invoke a shell.
  $settingsEscaped = [regex]::Replace($Value, '(\\*)"', '$1$1\"')
  $settingsEscaped = [regex]::Replace($settingsEscaped, '(\\+)$', '$1$1')
  return '"' + $settingsEscaped + '"'
}

function Invoke-SettingsCheck {
  param(
    [string]$Name,
    [string]$Executable,
    [string[]]$Arguments,
    [string]$Directory = $settingsRepository
  )
  $settingsCheckLog = Join-Path $settingsRunDirectory "$Name.log"
  $settingsStarted = [DateTime]::UtcNow.ToString('o')
  $settingsCheckExit = -1
  $settingsProcess = [System.Diagnostics.Process]::new()
  try {
    $settingsStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $settingsStartInfo.FileName = $Executable
    $settingsStartInfo.Arguments = ($Arguments | ForEach-Object { ConvertTo-SettingsNativeArgument $_ }) -join ' '
    $settingsStartInfo.WorkingDirectory = $Directory
    $settingsStartInfo.UseShellExecute = $false
    $settingsStartInfo.CreateNoWindow = $true
    $settingsStartInfo.RedirectStandardOutput = $true
    $settingsStartInfo.RedirectStandardError = $true
    $settingsStartInfo.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $settingsStartInfo.StandardErrorEncoding = [System.Text.UTF8Encoding]::new($false)
    $settingsProcess.StartInfo = $settingsStartInfo
    if (-not $settingsProcess.Start()) { throw 'Native process did not start.' }
    @{name=$Name;processId=$settingsProcess.Id;state='running';startedAtUtc=$settingsStarted} |
      ConvertTo-Json | Set-Content -LiteralPath $settingsActiveCheckPath -Encoding utf8
    $settingsOutputTask = $settingsProcess.StandardOutput.ReadToEndAsync()
    $settingsErrorTask = $settingsProcess.StandardError.ReadToEndAsync()
    $settingsProcess.WaitForExit()
    $settingsStdout = $settingsOutputTask.GetAwaiter().GetResult()
    $settingsStderr = $settingsErrorTask.GetAwaiter().GetResult()
    [System.IO.File]::WriteAllText(
      $settingsCheckLog,
      "[stdout]`n$settingsStdout`n[stderr]`n$settingsStderr",
      [System.Text.UTF8Encoding]::new($false)
    )
    $settingsCheckExit = $settingsProcess.ExitCode
  } catch {
    [System.IO.File]::AppendAllText($settingsCheckLog, $_.Exception.Message + "`n", [System.Text.UTF8Encoding]::new($false))
  } finally {
    $settingsProcess.Dispose()
    @{name=$Name;state='finished';exitCode=$settingsCheckExit;finishedAtUtc=[DateTime]::UtcNow.ToString('o')} |
      ConvertTo-Json | Set-Content -LiteralPath $settingsActiveCheckPath -Encoding utf8
  }
  $settingsRecords.Add([ordered]@{
    name = $Name
    executable = $Executable
    arguments = $Arguments
    directory = $Directory
    exitCode = $settingsCheckExit
    log = $settingsCheckLog
    startedAtUtc = $settingsStarted
    finishedAtUtc = [DateTime]::UtcNow.ToString('o')
  })
  Write-Output "$Name : exit $settingsCheckExit"
}

try {
  # Process-local writable tool state; caller environment is restored below.
  $env:APPDATA = Join-Path $settingsRepository 'build/settings-tool-state/roaming'
  $env:DART = $settingsDart
  $env:FLUTTER_ROOT = $FlutterRoot
  New-Item -ItemType Directory -Path $env:APPDATA -Force | Out-Null
  Invoke-SettingsCheck -Name 'dart-version' -Executable $settingsDart -Arguments @('--version')
  if ($RootGateOnly) {
    # DS/Viewer and HTTP checks already passed in the completed full run.
    # Reverify the entire root after the final test-fixture repairs and sync
    # the newly owner-approved canonical Settings guidance.
    Invoke-SettingsCheck -Name 'architecture' -Executable $settingsDart -Arguments @('tool/check_architecture.dart')
    Invoke-SettingsCheck -Name 'format' -Executable $settingsDart -Arguments @('format','--output=none','--set-exit-if-changed','.')
    $env:SETTINGS_CAPTURE_DIR = $null
    foreach ($settingsCommand in @('analyze','test')) {
      Invoke-SettingsCheck -Name "$settingsCommand-root" -Executable $settingsDart -Arguments @(
        $settingsFlutterTool,'--no-version-check','--suppress-analytics',$settingsCommand,'--no-pub'
      )
    }
    Invoke-SettingsCheck -Name 'agent-sync-write' -Executable $settingsDart -Arguments @('tool/agents/sync_agent_files.dart')
  } else {
  Invoke-SettingsCheck -Name 'content-boundary' -Executable $settingsDart -Arguments @('tool/settings/check_account_menu_content.dart')
  Invoke-SettingsCheck -Name 'mock-http-boundary' -Executable $settingsDart -Arguments @('tool/settings/check_account_menu_http.dart')
  Invoke-SettingsCheck -Name 'token-generation' -Executable 'node' -Arguments @('tool/tokens/generate_settings_menu_item.cjs','--check')
  Invoke-SettingsCheck -Name 'architecture' -Executable $settingsDart -Arguments @('tool/check_architecture.dart')
  # Non-mutating formatting preserves other in-progress work.
  if ($FoundationOnly -or $RepairsOnly) {
    $settingsFormatFiles = @(
      'lib/features/player_profile/src/domain/account_menu_content.dart',
      'lib/features/player_profile/src/data/account_menu_content_codec.dart',
      'lib/features/player_profile/src/presentation/widgets/account_menu_item.dart',
      'test/features/player_profile/account_menu_content_test.dart',
      'test/features/player_profile/support/account_menu_content_cases.dart',
      'test/features/player_profile/account_menu_item_test.dart',
      'test/features/player_profile/account_menu_item_capture_test.dart',
      'test/features/player_profile/account_menu_font_probe_test.dart',
      'tool/settings/check_account_menu_content.dart',
      'tool/settings/check_account_menu_http.dart'
    )
    Invoke-SettingsCheck -Name 'format-foundation' -Executable $settingsDart -Arguments (@('format','--output=none','--set-exit-if-changed') + $settingsFormatFiles)
  } else {
    Invoke-SettingsCheck -Name 'format' -Executable $settingsDart -Arguments @('format','--output=none','--set-exit-if-changed','.')
  }

  if (-not $RepairsOnly) {
    $env:SETTINGS_CAPTURE_DIR = $settingsCaptureDirectory
    Invoke-SettingsCheck -Name 'row-render-capture' -Executable $settingsDart -Arguments @(
      $settingsFlutterTool,'--no-version-check','--suppress-analytics',
      'test','--no-pub','test/features/player_profile/account_menu_item_capture_test.dart'
    )
  }
  $env:SETTINGS_CAPTURE_DIR = $null
  Invoke-SettingsCheck -Name 'settings-foundation-tests' -Executable $settingsDart -Arguments @(
    $settingsFlutterTool,'--no-version-check','--suppress-analytics','test','--no-pub',
    'test/features/player_profile/account_menu_content_test.dart',
    'test/features/player_profile/account_menu_item_test.dart'
  )
  if (-not $RepairsOnly) {
    $env:SETTINGS_CAPTURE_DIR = $settingsCaptureDirectory
    Invoke-SettingsCheck -Name 'font-probe' -Executable $settingsDart -Arguments @(
      $settingsFlutterTool,'--no-version-check','--suppress-analytics','test','--no-pub',
      'test/features/player_profile/account_menu_font_probe_test.dart'
    )
  }
  $env:SETTINGS_CAPTURE_DIR = $null
  if ($FoundationOnly -or $RepairsOnly) {
    # Keep fresh analyzer diagnostics visible; unrelated baseline warnings are
    # not waived merely because the functional run is focused.
    Invoke-SettingsCheck -Name 'analyze-root' -Executable $settingsDart -Arguments @(
      $settingsFlutterTool,'--no-version-check','--suppress-analytics','analyze','--no-pub'
    )
  }
  if ($RepairsOnly) {
    foreach ($settingsCommand in @('analyze','test')) {
      Invoke-SettingsCheck -Name "$settingsCommand-viewer" -Executable $settingsDart -Directory (Join-Path $settingsRepository 'apps/design_system_viewer') -Arguments @(
        $settingsFlutterTool,'--no-version-check','--suppress-analytics',$settingsCommand,'--no-pub'
      )
    }
  }
  if (-not $FoundationOnly -and -not $RepairsOnly) {
    foreach ($settingsProject in @(
    @{Name='root';Directory=$settingsRepository},
    @{Name='ds';Directory=(Join-Path $settingsRepository 'packages/design_system')},
    @{Name='viewer';Directory=(Join-Path $settingsRepository 'apps/design_system_viewer')}
    )) {
      foreach ($settingsCommand in @('analyze','test')) {
      Invoke-SettingsCheck -Name "$settingsCommand-$($settingsProject.Name)" -Executable $settingsDart -Directory $settingsProject.Directory -Arguments @(
        $settingsFlutterTool,'--no-version-check','--suppress-analytics',$settingsCommand,'--no-pub'
      )
      }
    }
    Invoke-SettingsCheck -Name 'agent-sync-write' -Executable $settingsDart -Arguments @('tool/agents/sync_agent_files.dart')
  }
  }
  Invoke-SettingsCheck -Name 'agent-sync-check' -Executable $settingsDart -Arguments @('tool/agents/sync_agent_files.dart','--check')

  $settingsSourceDocuments = @(
    'docs/reports/setting/settings-implementation-prd-v2.md',
    'docs/reports/setting/settings-wireframe-navigation-audit-v2.md',
    'docs/reports/setting/settings-phase-01-report.md'
  ) | ForEach-Object {
    $settingsSourcePath = Join-Path $settingsRepository $_
    @{path=$_;sha256=(Get-FileHash -LiteralPath $settingsSourcePath -Algorithm SHA256).Hash}
  }
  $settingsImages = @()
  if (Test-Path -LiteralPath $settingsCaptureDirectory) {
    $settingsImages = @(Get-ChildItem -LiteralPath $settingsCaptureDirectory -Filter '*.png' -File | ForEach-Object {
      @{path=$_.FullName;sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
    })
  }
  $settingsFailed = @($settingsRecords | Where-Object exitCode -NE 0)
  $settingsCodeAfter = @(Get-SettingsCodeHashes)
  $settingsCodeStable = @($settingsCodeBefore | Where-Object {
    $settingsBeforeItem = $_
    $settingsMatchingAfter = $settingsCodeAfter | Where-Object path -EQ $settingsBeforeItem.path
    $settingsMatchingAfter.sha256 -ne $settingsBeforeItem.sha256
  }).Count -eq 0
  $settingsExpectedCaptureCount = $(if ($RepairsOnly -or $RootGateOnly) {0} else {8})
  $settingsAllChecksPassed = $settingsFailed.Count -eq 0 -and $settingsImages.Count -eq $settingsExpectedCaptureCount -and $settingsCodeStable
  $settingsSummary = [ordered]@{
    schemaVersion = '1.0'
    runId = $settingsRunId
    mode = $(if ($RootGateOnly) {'root-gate-only'} elseif ($RepairsOnly) {'repairs-only'} elseif ($FoundationOnly) {'foundation-only'} else {'full-required-checks'})
    sourceDocuments = $settingsSourceDocuments
    sourceCodeBefore = $settingsCodeBefore
    sourceCodeAfter = $settingsCodeAfter
    sourceCodeStable = $settingsCodeStable
    checks = @($settingsRecords.ToArray())
    captures = $settingsImages
    expectedCaptureCount = $settingsExpectedCaptureCount
    allRequiredCommandsPassed = -not $FoundationOnly -and -not $RepairsOnly -and -not $RootGateOnly -and $settingsFailed.Count -eq 0
    selectedCommandsPassed = $settingsFailed.Count -eq 0
    captureSetComplete = $(if ($RepairsOnly -or $RootGateOnly) {$null} else {$settingsImages.Count -eq 8})
    result = $(if (-not $settingsAllChecksPassed) {'CHECKS_INCOMPLETE'} elseif ($FoundationOnly -or $RepairsOnly -or $RootGateOnly) {'FOCUSED_CHECKS_PASSED_REQUIRES_REVIEW'} else {'CHECKS_PASSED_REQUIRES_VISUAL_REVIEW'})
    phaseAccepted = $false
    note = 'Command exits and PNG existence do not prove Figma fidelity, platform behavior or phase completion.'
  }
  $settingsSummaryPath = Join-Path $settingsRunDirectory 'results.json'
  $settingsSummary | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $settingsSummaryPath -Encoding utf8
  $settingsRunFinished = $true
  Write-Output "Evidence: $settingsSummaryPath"
  Write-Output "Result: $($settingsSummary.result); phase acceptance requires separate evidence review."
  if (-not $settingsAllChecksPassed) { exit 1 }
} finally {
  $env:APPDATA = $settingsPreviousAppData
  $env:DART = $settingsPreviousDart
  $env:FLUTTER_ROOT = $settingsPreviousFlutterRoot
  $env:SETTINGS_CAPTURE_DIR = $settingsPreviousCapture
  @{runId=$settingsRunId;state=$(if ($settingsRunFinished) {'finished'} else {'aborted'});scriptProcessId=$PID;finishedAtUtc=[DateTime]::UtcNow.ToString('o')} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $settingsRunDirectory 'run-state.json') -Encoding utf8
}
