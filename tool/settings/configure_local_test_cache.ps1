[CmdletBinding()]
param()

# Regenerate tool package configurations from unchanged lockfiles, using only
# the workspace SDK copy and public packages already copied by the owner.
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsSdk = Join-Path $settingsRepository '.dart_tool/settings-flutter-sdk'
$settingsCache = Join-Path $settingsRepository '.dart_tool/settings-pub-cache'
$settingsDart = Join-Path $settingsSdk 'bin/cache/dart-sdk/bin/dart.exe'
if (-not (Test-Path -LiteralPath $settingsDart) -or
    -not (Test-Path -LiteralPath (Join-Path $settingsCache 'hosted/pub.dev/test-1.31.1/pubspec.yaml'))) {
  throw 'The existing SDK copy and completed public dependency copy are required.'
}
$settingsOldAppData = $env:APPDATA
$settingsOldCache = $env:PUB_CACHE
$settingsOldSdk = $env:FLUTTER_ROOT
try {
  $env:APPDATA = Join-Path $settingsRepository 'build/settings-tool-state/roaming'
  $env:PUB_CACHE = $settingsCache
  $env:FLUTTER_ROOT = $settingsSdk
  foreach ($settingsPackage in @(
    (Join-Path $settingsSdk 'packages/flutter_tools'),
    $settingsRepository,
    (Join-Path $settingsRepository 'packages/design_system'),
    (Join-Path $settingsRepository 'apps/design_system_viewer')
  )) {
    Push-Location -LiteralPath $settingsPackage
    try {
      & $settingsDart pub get --offline --enforce-lockfile
      if ($LASTEXITCODE -ne 0) { throw "Offline locked dependency resolution failed: $settingsPackage" }
    } finally { Pop-Location }
  }
} finally {
  $env:APPDATA = $settingsOldAppData
  $env:PUB_CACHE = $settingsOldCache
  $env:FLUTTER_ROOT = $settingsOldSdk
}
