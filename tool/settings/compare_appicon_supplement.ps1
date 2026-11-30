[CmdletBinding()]
param()

# Read-only pixel comparison of old/new cells. No image is edited or approved.
$ErrorActionPreference = 'Stop'
$settingsRepository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
Add-Type -AssemblyName System.Drawing
$settingsDrawingReferences = @([System.Drawing.Bitmap].Assembly.Location, [System.Drawing.Color].Assembly.Location)
if ($PSVersionTable.PSEdition -eq 'Core') {
  $settingsDrawingReferences += Join-Path $PSHOME 'System.Private.Windows.GdiPlus.dll'
  $settingsDrawingReferences += Join-Path $PSHOME 'System.Private.Windows.Core.dll'
}
Add-Type -ReferencedAssemblies $settingsDrawingReferences -TypeDefinition @'
using System;
using System.Drawing;
public static class SettingsIconCellComparison {
  public static string Samples = "";
  public static int[] Compare(string baseline, string candidate, int insertion, bool rtl) {
    using(var oldImage = new Bitmap(baseline))
    using(var newImage = new Bitmap(candidate)) {
      var result = new int[208];
      Samples = "";
      for(int oldIndex=0;oldIndex<208;oldIndex++) {
        int newIndex=oldIndex>=insertion?oldIndex+2:oldIndex;
        int oldColumn=rtl?7-oldIndex%8:oldIndex%8;
        int newColumn=rtl?7-newIndex%8:newIndex%8;
        for(int y=0;y<120;y++) for(int x=0;x<100;x++) {
          if(oldImage.GetPixel(oldColumn*100+x,oldIndex/8*120+y).ToArgb()!=
             newImage.GetPixel(newColumn*100+x,newIndex/8*120+y).ToArgb()) {
            if(result[oldIndex]<3) Samples += oldIndex+":"+x+","+y+";";
            result[oldIndex]++;
          }
        }
      }
      return result;
    }
  }
}
'@
$settingsRegistry = Get-Content -LiteralPath (Join-Path $settingsRepository 'packages/design_system/lib/src/icons/generated/icon_registry.g.dart') -Raw
$settingsIds = @(([regex]::Match($settingsRegistry, 'enum AppIconId \{([\s\S]*?)\}')).Groups[1].Value.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$settingsInsertion = [Array]::IndexOf($settingsIds, 'socialLeaderboard') * 2
if ($settingsIds.Count -ne 105 -or $settingsInsertion -lt 0) { throw 'Unexpected icon inventory; review mapping first.' }
$settingsDirectory = Join-Path $settingsRepository 'packages/design_system/test/goldens/failures'
$settingsResults = @()
foreach ($settingsMaster in (Get-ChildItem -LiteralPath $settingsDirectory -Filter 'appicon-*_masterImage.png')) {
  $settingsCandidate = $settingsMaster.FullName.Replace('_masterImage.png', '_testImage.png')
  if (-not (Test-Path -LiteralPath $settingsCandidate)) { throw 'Missing candidate pair.' }
  $settingsDifferences = [SettingsIconCellComparison]::Compare($settingsMaster.FullName, $settingsCandidate, $settingsInsertion, $settingsMaster.Name.StartsWith('appicon-fa-'))
  $settingsResults += [ordered]@{
    baseline = $settingsMaster.Name
    baselineSha256 = (Get-FileHash -LiteralPath $settingsMaster.FullName -Algorithm SHA256).Hash
    candidateSha256 = (Get-FileHash -LiteralPath $settingsCandidate -Algorithm SHA256).Hash
    comparedOriginalCells = 208
    changedOriginalCells = @($settingsDifferences | Where-Object { $_ -ne 0 }).Count
    changedPixelsInOriginalCells = ($settingsDifferences | Measure-Object -Sum).Sum
    differencesByOriginalCell = @($settingsDifferences)
    differenceSamples = [SettingsIconCellComparison]::Samples
  }
}
[ordered]@{
  method = 'Read-only original208 cell comparison, mapping insertion of Social Leaderboard fill/outline. New pair is separately source-backed by design/icons/supplements.json.'
  insertionIndex = $settingsInsertion
  sourceConcepts = 105
  results = $settingsResults
  baselineUpdated = $false
  phaseAccepted = $false
} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $settingsRepository 'docs/reports/setting/evidence/phase-01/appicon-supplement-baseline-comparison.json') -Encoding utf8
$settingsResults | ForEach-Object { [pscustomobject]$_ } |
  Select-Object baseline, changedOriginalCells, changedPixelsInOriginalCells | Format-Table -AutoSize
