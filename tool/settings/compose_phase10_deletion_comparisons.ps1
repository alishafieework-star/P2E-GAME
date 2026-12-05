$ErrorActionPreference = 'Stop'
$settingsProject = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$settingsEvidence = Join-Path $settingsProject 'docs/reports/setting/evidence/phase-10'
Add-Type -AssemblyName System.Drawing
$settingsPairs = @(
  @('intro','229349',$false), @('reason-route','229193',$false),
  @('confirm','229225',$false), @('code-empty','229247',$true),
  @('code-filled','229273',$true), @('code-error','229299',$true),
  @('deleted','229325',$false)
)
$settingsRecords = @()
foreach ($settingsPair in $settingsPairs) {
  $settingsName = 'phase10-deletion-' + $settingsPair[0]
  $settingsSourcePath = Join-Path $settingsEvidence ('source/23168-' + $settingsPair[1] + '.png')
  $settingsRuntimePath = Join-Path $settingsEvidence ('runtime/' + $settingsName + '.png')
  $settingsSource = [Drawing.Image]::FromFile($settingsSourcePath)
  $settingsRuntime = [Drawing.Image]::FromFile($settingsRuntimePath)
  try {
    if ($settingsSource.Width -ne 402 -or $settingsRuntime.Width -ne 402 -or $settingsSource.Height -ne 874 -or $settingsRuntime.Height -ne 874) { throw 'Unexpected source/runtime viewport.' }
    # App-owned pixels only. Fixture keyboard insets are not a native keyboard.
    $settingsBottom = if ($settingsPair[2]) {543} else {862}
    $settingsRect = [Drawing.Rectangle]::new(0,54,402,$settingsBottom - 54)
    $settingsComposite = [Drawing.Bitmap]::new(804,$settingsRect.Height)
    $settingsGraphics = [Drawing.Graphics]::FromImage($settingsComposite)
    try {
      $settingsGraphics.DrawImage($settingsSource,[Drawing.Rectangle]::new(0,0,402,$settingsRect.Height),$settingsRect,[Drawing.GraphicsUnit]::Pixel)
      $settingsGraphics.DrawImage($settingsRuntime,[Drawing.Rectangle]::new(402,0,402,$settingsRect.Height),$settingsRect,[Drawing.GraphicsUnit]::Pixel)
      $settingsComparison = 'runtime/' + $settingsName + '-comparison.png'
      $settingsComposite.Save((Join-Path $settingsEvidence $settingsComparison),[Drawing.Imaging.ImageFormat]::Png)
      $settingsRecords += [ordered]@{
        sourceNode = '23168:' + $settingsPair[1]
        source = 'source/23168-' + $settingsPair[1] + '.png'
        runtime = 'runtime/' + $settingsName + '.png'
        comparison = $settingsComparison
        sourceSha256 = (Get-FileHash -LiteralPath $settingsSourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
        runtimeSha256 = (Get-FileHash -LiteralPath $settingsRuntimePath -Algorithm SHA256).Hash.ToLowerInvariant()
        appCrop = @(0,54,402,$settingsRect.Height)
        verdict = 'Requires final acceptance; dynamic payload/cooldown and E-146 copy may differ. Fixture gateway and insets do not prove native or full-stack deletion.'
      }
    } finally { $settingsGraphics.Dispose(); $settingsComposite.Dispose() }
  } finally { $settingsSource.Dispose(); $settingsRuntime.Dispose() }
}
[ordered]@{date='2026-12-04';figmaAccess='read-only';left='Figma';right='Flutter';nativeKeyboard='not drawn; app area only';records=$settingsRecords} |
  ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $settingsEvidence 'phase10-deletion-comparisons.json') -Encoding utf8
Write-Output 'Created seven app-content comparisons; no acceptance inferred.'
