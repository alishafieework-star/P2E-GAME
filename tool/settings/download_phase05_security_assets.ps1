$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$folder = Join-Path $projectRoot 'design/figma/2026-12-02_settings-security-instances'
$assetFolder = Join-Path $folder 'artwork'
New-Item -ItemType Directory -Path $assetFolder -Force | Out-Null
# Exact original URLs returned by read-only Figma get_design_context.
$items = @(
  @('deviceLinkComputer', '14806', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', '23168:228307'),
  @('devicePhone', 'a4fd6', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', 'I23168:228314;20686:198695'),
  @('deviceSignOutOthers', 'd44c3', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', 'I23168:228316;20686:198695'),
  @('deviceDesktop', '8e883', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', 'I23168:228320;20686:198682'),
  @('deviceTablet', 'e29fb', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', 'I23168:228322;20686:198682'),
  @('deviceInactive', 'bfbc1', 'fc9f79c7-054d-4649-b3e5-c7c03cc6a7d2', 'I23168:228326;20686:198682'),
  @('twoStepOn', '898d9', '2b0c2783-a926-45d4-adbd-68304cb6f08d', '23168:228397'),
  @('twoStepPassword', '8f6a9', '2b0c2783-a926-45d4-adbd-68304cb6f08d', 'I23168:228404;20686:198682'),
  @('twoStepRecoveryEmail', '1b5f1', '2b0c2783-a926-45d4-adbd-68304cb6f08d', 'I23168:228406;20686:198682'),
  @('twoStepHint', '74dfd', '2b0c2783-a926-45d4-adbd-68304cb6f08d', 'I23168:228408;20686:198682'),
  @('twoStepTurnOff', '072d9', '2b0c2783-a926-45d4-adbd-68304cb6f08d', 'I23168:228410;20686:198706')
)
$artworks = @()
foreach ($item in $items) {
  $target = Join-Path $assetFolder ($item[1] + '.svg')
  & curl.exe --fail --location --silent --show-error --max-time 30 ('https://www.figma.com/api/mcp/asset/' + $item[2] + '/' + $item[1] + '.svg') --output $target
  if ($LASTEXITCODE -ne 0) { throw ('Download failed: ' + $item[0]) }
  [xml]$svg = Get-Content -LiteralPath $target -Raw
  $width = [double]$svg.DocumentElement.width
  $height = [double]$svg.DocumentElement.height
  if ($width -le 0 -or $height -le 0) { throw 'Missing SVG dimensions' }
  $artworks += [ordered]@{id=$item[0];file=$item[1]+'.svg';nodeId=$item[3];sha256=(Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash;width=$width;height=$height;mirrorInRtl=$false}
}
[ordered]@{fileKey='fIJ70UuEUkL93YMFsNeket';evidence='docs/reports/setting/evidence/phase-05/source';artworks=$artworks} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $folder 'artwork.json') -Encoding utf8
$artworks | ForEach-Object { [pscustomobject]$_ } | Select-Object id,width,height
