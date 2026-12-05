$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$folder = Join-Path $projectRoot 'design/figma/2026-12-01_settings-password-instances'
$assetFolder = Join-Path $folder 'artwork'
New-Item -ItemType Directory -Path $assetFolder -Force | Out-Null
# Source URLs returned by read-only get_design_context; no Figma writes.
$items = @(
  @('passwordOtpDivider', 'af88d', '69e6a187-2b6c-40bb-a1f9-905650e07190', '23168:176805'),
  @('securityPassword', 'a03b4', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229803;20686:198682'),
  @('securityTwoStep', 'ae38e', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229809;20686:198682'),
  @('securityAlerts', '1c84a', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229811;20686:198706'),
  @('securityDevices', 'e3975', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229815;20686:198682'),
  @('passwordEye', '07379', '0b218fa9-4352-4017-84d0-e9e2cd885fb0', 'I23168:229554;18675:15136'),
  @('passwordEyeOff', 'fd822', '53adc2f9-04cb-49d3-93ce-3d3abb022201', 'I23168:229603;18675:14994'),
  @('passwordKeyboardHandle', 'cc149', '53adc2f9-04cb-49d3-93ce-3d3abb022201', '23168:229595'),
  @('passwordRecoveryEmail', '871c2', '35b17a8e-a166-47f7-a481-4683daaeace6', 'I23168:229653;20303:55'),
  @('passwordRecoveryPhone', 'c70f5', '35b17a8e-a166-47f7-a481-4683daaeace6', 'I23168:229654;20303:44'),
  @('passwordRuleMet', '6fded', '0b218fa9-4352-4017-84d0-e9e2cd885fb0', '23168:229767'),
  @('passwordStrengthSegment', '639d6', '0b218fa9-4352-4017-84d0-e9e2cd885fb0', '23168:229749'),
  @('passwordToastCheck', '8bf37', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229792;19845:30'),
  @('passwordToastClose', '63276', 'a4b5ce6f-9462-432a-bbbb-7671b76e536d', 'I23168:229792;19845:34')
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
