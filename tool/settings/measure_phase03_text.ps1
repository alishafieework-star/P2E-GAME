[CmdletBinding()]
param([switch]$PreAlignment)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$evidence = Join-Path $PSScriptRoot '../../docs/reports/setting/evidence/phase-03'
$sourcePath = Join-Path $evidence 'source/224754-native.png'
$runtimeName = if ($PreAlignment) {
  'edit-identity-expand-en-402-1x.png'
} else {
  'edit-identity-expand-en-402-1x-aligned.png'
}
$measurementName = if ($PreAlignment) {
  'edit-expand-text-before-alignment.json'
} else {
  'edit-expand-text-measurements.json'
}
$runtimePath = Join-Path $evidence "runtime/edit-identity/$runtimeName"

# Each rectangle isolates one identically worded text run and its flat surface.
# Coordinates are half-open. Existing media, controls and OS chrome are excluded.
$runs = @(
  @{ text = 'Edit profile'; bounds = @(23, 136, 156, 165) },
  @{ text = 'Tap to change your avatar'; bounds = @(129, 290, 273, 306) },
  @{ text = 'Display name'; bounds = @(22, 327, 133, 351) },
  @{ text = 'Shown on your profile and leaderboards'; bounds = @(22, 421, 285, 443) },
  @{ text = 'Username'; bounds = @(22, 457, 108, 475) },
  @{ text = 'ardeshir_r'; bounds = @(64, 500, 160, 524) },
  @{ text = 'Available'; bounds = @(319, 500, 376, 525) },
  @{ text = 'Bio'; bounds = @(23, 585, 46, 603) },
  @{ text = 'Favourite games'; bounds = @(22, 779, 145, 804) }
)

function Measure-Ink([System.Drawing.Bitmap]$bitmap, [int[]]$bounds) {
  $left, $top, $right, $bottom = $bounds
  $background = $bitmap.GetPixel($left, $top).R
  $peak = 0
  $pixels = [System.Collections.Generic.List[object]]::new()
  for ($y = $top; $y -lt $bottom; $y++) {
    for ($x = $left; $x -lt $right; $x++) {
      $contrast = [Math]::Max(0, $bitmap.GetPixel($x, $y).R - $background)
      if ($contrast -eq 0) { continue }
      $pixels.Add(@{ x = $x; y = $y; contrast = $contrast })
      $peak = [Math]::Max($contrast, $peak)
    }
  }
  if ($peak -eq 0) { throw "No text ink found in $bounds." }
  $visible = @($pixels | Where-Object { $_.contrast -ge (0.15 * $peak) })
  $inkLeft = ($visible.x | Measure-Object -Minimum).Minimum
  $inkTop = ($visible.y | Measure-Object -Minimum).Minimum
  $inkRight = ($visible.x | Measure-Object -Maximum).Maximum
  $inkBottom = ($visible.y | Measure-Object -Maximum).Maximum
  return [ordered]@{
    backgroundRed = $background
    peakContrastRed = $peak
    inkBounds = @($inkLeft, $inkTop, ($inkRight - $inkLeft + 1), ($inkBottom - $inkTop + 1))
    pixelsAtHalfPeak = @($pixels | Where-Object { $_.contrast -ge (0.5 * $peak) }).Count
    normalizedInk = [Math]::Round(($pixels.contrast | Measure-Object -Sum).Sum / $peak, 2)
  }
}

$source = [System.Drawing.Bitmap]::new([IO.Path]::GetFullPath($sourcePath))
$runtime = [System.Drawing.Bitmap]::new([IO.Path]::GetFullPath($runtimePath))
try {
  if ($source.Width -ne 402 -or $source.Height -ne 1148 -or
      $runtime.Size -ne $source.Size) {
    throw 'Expected the 402×1148 native Figma and runtime Edit Expand pair.'
  }
  $measurements = foreach ($run in $runs) {
    [ordered]@{
      text = $run.text
      crop = $run.bounds
      figma = Measure-Ink $source $run.bounds
      flutter = Measure-Ink $runtime $run.bounds
    }
  }
  [ordered]@{
    method = 'Unscaled 1× PNG crops. RGB red-channel contrast over a flat neutral surface. Relative contrast is diagnostic only.'
    source = 'source/224754-native.png'
    runtime = "runtime/edit-identity/$runtimeName"
    sourceSha256 = (Get-FileHash -LiteralPath $sourcePath).Hash
    runtimeSha256 = (Get-FileHash -LiteralPath $runtimePath).Hash
    measurements = @($measurements)
  } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence $measurementName) -Encoding utf8NoBOM
} finally {
  $source.Dispose()
  $runtime.Dispose()
}
