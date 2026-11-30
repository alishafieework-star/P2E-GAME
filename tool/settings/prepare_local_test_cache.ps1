[CmdletBinding()]
param()

# One-time copy of installed public dependencies into this workspace. No ACL,
# security, credentials, original SDK/cache or global configuration is changed.
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsCacheDestination = [IO.Path]::GetFullPath((Join-Path $settingsRepository '.dart_tool/settings-pub-cache'))
$settingsAllowedRoot = [IO.Path]::GetFullPath((Join-Path $settingsRepository '.dart_tool')) + [IO.Path]::DirectorySeparatorChar
if (-not $settingsCacheDestination.StartsWith($settingsAllowedRoot, [StringComparison]::OrdinalIgnoreCase)) {
  throw 'Dependency copy must remain in the workspace tool directory.'
}
$settingsInstalledCache = $(if ($env:PUB_CACHE) { $env:PUB_CACHE } else { Join-Path $env:LOCALAPPDATA 'Pub/Cache' })
foreach ($settingsPublicDirectory in @('hosted/pub.dev', 'hosted-hashes/pub.dev')) {
  $settingsSource = Join-Path $settingsInstalledCache $settingsPublicDirectory
  $settingsDestination = Join-Path $settingsCacheDestination $settingsPublicDirectory
  if (-not (Test-Path -LiteralPath $settingsSource)) {
    throw "Installed public package directory not found: $settingsSource"
  }
  & robocopy $settingsSource $settingsDestination /E /NFL /NDL /NJH /NJS /R:0 /W:0
  if ($LASTEXITCODE -gt 7) { throw "Public dependency copy failed: robocopy exit $LASTEXITCODE" }
}
Write-Output "Public dependency copy ready: $settingsCacheDestination"
Write-Output 'No credentials or SDK lock files were copied. Offline package resolution and tests remain separate.'
