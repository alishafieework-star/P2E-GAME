[CmdletBinding()]
param()

# Read-only measurement. No image edit, tolerance, golden update or acceptance.
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settingsEvidence = Join-Path $settingsRepository 'docs/reports/setting/evidence/phase-02'
Add-Type -AssemblyName System.Drawing
$settingsDrawingReferences = @([System.Drawing.Bitmap].Assembly.Location, [System.Drawing.Color].Assembly.Location)
if ($PSVersionTable.PSEdition -eq 'Core') {
  $settingsDrawingReferences += Join-Path $PSHOME 'System.Private.Windows.GdiPlus.dll'
  $settingsDrawingReferences += Join-Path $PSHOME 'System.Private.Windows.Core.dll'
}
Add-Type -ReferencedAssemblies $settingsDrawingReferences -TypeDefinition @'
using System;
using System.Drawing;
public static class SettingsPhase02PixelEvidence {
  public static double[] Compare(string sourcePath, string runtimePath, int sourceY, int runtimeY, int height, bool rounded) {
    using (var source = new Bitmap(sourcePath)) using (var runtime = new Bitmap(runtimePath)) {
      if(source.Width != 402 || runtime.Width != source.Width || height <= 0 || sourceY < 0 || runtimeY < 0 ||
         sourceY + height > source.Height || runtimeY + height > runtime.Height)
        throw new ArgumentException("Source/capture geometry is not the expected native pair.");
      long compared=0, changed=0, sum=0; int max=0;
      for(int y=0;y<height;y++) for(int x=0;x<source.Width;x++) {
        if (rounded && y<24) {
          double dx=x<24 ? 24-x : x>=source.Width-24 ? x-(source.Width-25) : 0;
          double dy=24-y;
          if(dx>0 && dx*dx+dy*dy>24*24) continue;
        }
        var a=source.GetPixel(x,sourceY+y); var b=runtime.GetPixel(x,runtimeY+y);
        var d=Math.Abs(a.R-b.R)+Math.Abs(a.G-b.G)+Math.Abs(a.B-b.B);
        compared++; sum+=d; if(d!=0) changed++; max=Math.Max(max,d);
      }
      return new double[] {compared, changed, (double)changed/compared, (double)sum/compared/3, max};
    }
  }
}
'@
$settingsCases = @(
  @{ name='menu-expand'; source='23168-224112.png'; runtime='settings-phase02-menu-1130-en-1x.png'; sourceY=54; runtimeY=54; height=1064; rounded=$false },
  @{ name='menu-viewport'; source='23168-224050.png'; runtime='settings-phase02-menu-874-en-1x.png'; sourceY=54; runtimeY=54; height=808; rounded=$false },
  @{ name='signout-surface'; source='23168-224555.png'; runtime='settings-phase02-signout-surface.png'; sourceY=660; runtimeY=0; height=214; rounded=$true },
  @{ name='help-surface'; source='23168-224480.png'; runtime='settings-phase02-help-surface.png'; sourceY=660; runtimeY=0; height=214; rounded=$true },
  @{ name='switch-surface'; source='23168-224175.png'; runtime='settings-phase02-switch-surface.png'; sourceY=543; runtimeY=0; height=331; rounded=$true }
)
$settingsResults = foreach ($settingsCase in $settingsCases) {
  $settingsSource = Join-Path $settingsEvidence "source/$($settingsCase.source)"
  $settingsRuntime = Join-Path $settingsEvidence "runtime/$($settingsCase.runtime)"
  $settingsMeasured = [SettingsPhase02PixelEvidence]::Compare($settingsSource, $settingsRuntime,
    $settingsCase.sourceY, $settingsCase.runtimeY, $settingsCase.height, $settingsCase.rounded)
  [ordered]@{
    name=$settingsCase.name; source=$settingsCase.source; runtime=$settingsCase.runtime
    sourceSha256=(Get-FileHash -LiteralPath $settingsSource -Algorithm SHA256).Hash
    runtimeSha256=(Get-FileHash -LiteralPath $settingsRuntime -Algorithm SHA256).Hash
    sourceY=$settingsCase.sourceY; runtimeY=$settingsCase.runtimeY; height=$settingsCase.height
    comparedPixels=[long]$settingsMeasured[0]; changedPixels=[long]$settingsMeasured[1]
    changedFraction=$settingsMeasured[2]; meanAbsoluteChannelDelta=$settingsMeasured[3]; maxRgbSumDelta=$settingsMeasured[4]
  }
}
if (@($settingsResults).Count -ne 5) { throw 'Missing source comparison pair; no result will be published.' }
[ordered]@{
  method='Exact RGB comparison at native DPR1; no tolerance or acceptance inferred'
  excluded='Native OS chrome for Main; outside rounded top corners for isolated surfaces; old Sheet underlays excluded under D-238'
  visualVerdict='IN_PROGRESS; source/runtime text raster differs; D-236 applies only to its historical row'
  results=@($settingsResults)
} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $settingsEvidence 'source-runtime-pixel-measurements.json') -Encoding utf8
$settingsResults | ForEach-Object { [pscustomobject]$_ } | Select-Object name, comparedPixels, changedPixels, changedFraction
