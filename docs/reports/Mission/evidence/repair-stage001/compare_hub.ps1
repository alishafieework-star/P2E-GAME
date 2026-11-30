param([string]$Repository = (Resolve-Path (Join-Path $PSScriptRoot '../../../../..')).Path)
Add-Type -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
public static class HubRepairCompare {
  public static double Compare(string referencePath, string capturePath, string output) {
    using var a = new Bitmap(referencePath);
    using var b = new Bitmap(capturePath);
    if (a.Size != b.Size) throw new ArgumentException("Source/capture dimensions differ");
    using var panel = new Bitmap(a.Width*4,a.Height);
    int count=0;
    for(int y=0;y<a.Height;y++) for(int x=0;x<a.Width;x++) {
      var p=a.GetPixel(x,y);var q=b.GetPixel(x,y);
      var d=Math.Max(Math.Abs(p.R-q.R),Math.Max(Math.Abs(p.G-q.G),Math.Abs(p.B-q.B)));
      if(d>0)count++;
      panel.SetPixel(x,y,p);panel.SetPixel(x+a.Width,y,q);
      panel.SetPixel(x+a.Width*2,y,Color.FromArgb(d,d,d));
      panel.SetPixel(x+a.Width*3,y,Color.FromArgb((p.R+q.R)/2,(p.G+q.G)/2,(p.B+q.B)/2));
    }
    panel.Save(output,ImageFormat.Png);
    return (double)count/(a.Width*a.Height);
  }
}
'@ -ReferencedAssemblies System.Drawing.Common,System.Drawing.Primitives,System.Private.Windows.GdiPlus,System.Private.Windows.Core
$repairComparisons = foreach ($repairPair in @(@('23115-58748',874),@('23115-58887',2189))) {
  $repairId=$repairPair[0]
  $repairHeight=$repairPair[1]
  $repairCapture=Join-Path $PSScriptRoot "hub-headless-$repairHeight.png"
  $repairSource=Join-Path $Repository "docs/reports/Mission/evidence/figma/$repairId.png"
  $repairOutput=Join-Path $PSScriptRoot "$repairId-headless-comparison.png"
  [ordered]@{
    frame=$repairId
    width=402
    height=$repairHeight
    capture='Current MissionScreen with decoded development response, local media and source-aligned insets; headless Flutter'
    fractionDifferent=[HubRepairCompare]::Compare($repairSource,$repairCapture,$repairOutput)
    comparison=[System.IO.Path]::GetFileName($repairOutput)
    accepted=$false
    limitations=@('Native system glyphs/gesture line are not drawn','Capture host does not inject Navigation badge data','Complete Sponsored/Notification source artwork is pending','Ready/Waiting appearance and sample shelf counts remain different','Android APK/Profile interaction and motion are unverified')
  }
}
$repairComparisons | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'hub-comparison-headless.json') -Encoding utf8
