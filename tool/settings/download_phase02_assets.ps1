[CmdletBinding()]
param()

# Download only the read-only exports already returned by Figma design context.
# Preserve original SVG bytes. No Figma write, credential, SDK or ACL change.
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsManifestPath = Join-Path $settingsRepository '.dart_tool/settings-phase02/asset-downloads.json'
$settingsManifest = Get-Content -LiteralPath $settingsManifestPath -Raw | ConvertFrom-Json
$settingsTarget = Join-Path $settingsRepository 'docs/reports/setting/evidence/phase-02/source/assets'
New-Item -ItemType Directory -Path $settingsTarget -Force | Out-Null
$settingsResults = @()
foreach ($settingsAsset in $settingsManifest.assets) {
  if ($settingsAsset.file -notmatch '^[a-z0-9]+\.svg$' -or
      $settingsAsset.url -notmatch '^https://www\.figma\.com/api/mcp/asset/[a-f0-9-]+/[a-z0-9]+\.svg$') {
    throw 'Unexpected Figma asset location.'
  }
  $settingsPath = Join-Path $settingsTarget $settingsAsset.file
  & curl.exe -L --fail --silent --show-error --max-time 45 $settingsAsset.url -o $settingsPath
  if ($LASTEXITCODE -ne 0) { throw "Asset download failed: $($settingsAsset.file)" }
  $settingsXml = [xml](Get-Content -LiteralPath $settingsPath -Raw)
  if ($settingsXml.DocumentElement.LocalName -ne 'svg') { throw 'Expected original SVG.' }
  $settingsResults += [ordered]@{
    file = $settingsAsset.file
    sourceNode = $settingsAsset.sourceNode
    rawCodeNames = $settingsAsset.rawCodeNames
    sha256 = (Get-FileHash -LiteralPath $settingsPath -Algorithm SHA256).Hash
    width = $settingsXml.DocumentElement.GetAttribute('width')
    height = $settingsXml.DocumentElement.GetAttribute('height')
    viewBox = $settingsXml.DocumentElement.GetAttribute('viewBox')
  }
}
[ordered]@{
  fileKey = $settingsManifest.fileKey
  readOnly = $true
  downloadedAtUtc = [DateTime]::UtcNow.ToString('o')
  assets = $settingsResults
} | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath (Join-Path $settingsTarget 'manifest.json') -Encoding utf8
Write-Output "Original Figma SVGs downloaded: $($settingsResults.Count). No files were transformed."
