Add-Type -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
public static class SponsoredCompare {
  public static double Compare(string root) {
    using var reference = new Bitmap(root + "/sponsored-figma.png");
    using var capture = new Bitmap(root + "/sponsored-flutter-headless.png");
    if (reference.Size != capture.Size) throw new ArgumentException("Mismatched image sizes");
    using var panel = new Bitmap(reference.Width*4, reference.Height);
    int changed=0;
    for (int y=0;y<reference.Height;y++) for(int x=0;x<reference.Width;x++) {
      var a=reference.GetPixel(x,y); var b=capture.GetPixel(x,y);
      int d=Math.Max(Math.Abs(a.R-b.R),Math.Max(Math.Abs(a.G-b.G),Math.Abs(a.B-b.B)));
      if(d>0)changed++;
      panel.SetPixel(x,y,a);panel.SetPixel(x+reference.Width,y,b);
      panel.SetPixel(x+reference.Width*2,y,Color.FromArgb(d,d,d));
      panel.SetPixel(x+reference.Width*3,y,Color.FromArgb((a.R+b.R)/2,(a.G+b.G)/2,(a.B+b.B)/2));
    }
    panel.Save(root+"/sponsored-comparison-headless.png",ImageFormat.Png);
    return (double)changed/(reference.Width*reference.Height);
  }
}
'@ -ReferencedAssemblies System.Drawing.Common,System.Drawing.Primitives,System.Private.Windows.GdiPlus,System.Private.Windows.Core
$repairEvidence = 'D:/projects/My-Game/docs/reports/Mission/evidence/repair-stage001'
[ordered]@{
  sourceNode='23115:58764'
  capture='fresh headless Flutter; real bundled fonts; reference fixture; not Android APK'
  width=402
  height=354
  fractionDifferent=[SponsoredCompare]::Compare($repairEvidence)
  accepted=$false
  limitations=@('Original Sponsored glyph is missing','Complete root and Android motion remain unverified','Raster/font renderer differences are not waived')
} | ConvertTo-Json | Set-Content -LiteralPath "$repairEvidence/sponsored-comparison-headless.json" -Encoding utf8
