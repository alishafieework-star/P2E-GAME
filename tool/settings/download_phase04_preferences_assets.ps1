$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$folder = Join-Path $projectRoot 'design/figma/2026-12-02_settings-preferences-instances'
$assetFolder = Join-Path $folder 'artwork'
New-Item -ItemType Directory -Path $assetFolder -Force | Out-Null
# Exact original URLs returned by read-only Figma get_design_context.
$items = @(
  @('settingsNotifications', '73567', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227685;20686:198682'),
  @('settingsSound', '53b11', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227687;20686:198682'),
  @('settingsAppearance', '48cd9', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227689;20686:198682'),
  @('settingsLanguage', 'e28b5', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227691;20686:198682'),
  @('settingsResponsiblePlay', 'bfbc1', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227695;20686:198682'),
  @('settingsSecurity', '8b4ea', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227701;20686:198682'),
  @('settingsTwoStep', '15cf3', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227703;20686:198682'),
  @('settingsPrivacy', '65e65', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227707;20686:198682'),
  @('settingsLinked', '06719', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227709;20686:198682'),
  @('settingsStorage', 'e6614', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227713;20686:198682'),
  @('settingsHelp', 'e719f', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227717;20686:198682'),
  @('settingsLegal', '6f34f', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227719;20686:198682'),
  @('settingsAbout', '3fc0b', 'c705f382-9f76-411e-9c7d-4c0b44f07bf9', 'I23168:227721;20686:198682'),
  @('appearanceTextSize', '87ae8', '5759d712-bc21-4dca-b239-9784f2d7f38c', 'I23168:229438;20686:198682'),
  @('appearanceReduceMotion', 'd1b8e', '5759d712-bc21-4dca-b239-9784f2d7f38c', 'I23168:229440;20686:198719'),
  @('appearanceHomeBalance', '5b94f', '5759d712-bc21-4dca-b239-9784f2d7f38c', 'I23168:229442;20686:198706')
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
[ordered]@{fileKey='fIJ70UuEUkL93YMFsNeket';evidence='docs/reports/setting/evidence/phase-04/source';artworks=$artworks} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $folder 'artwork.json') -Encoding utf8
$artworks | ForEach-Object { [pscustomobject]$_ } | Select-Object id,width,height
