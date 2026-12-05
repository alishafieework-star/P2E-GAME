param([switch]$Security, [switch]$Preferences, [switch]$Privacy, [switch]$Addresses, [switch]$Legal, [switch]$Linked, [switch]$Delivery, [switch]$Preview)
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$evidence = Join-Path $projectRoot $(if($Addresses -or $Delivery -or $Preview){'docs/reports/setting/evidence/phase-07'}elseif($Privacy -or $Legal -or $Linked){'docs/reports/setting/evidence/phase-06'} elseif ($Preferences) { 'docs/reports/setting/evidence/phase-04' } else { 'docs/reports/setting/evidence/phase-05' })
if($Preview -and ($Security -or $Preferences -or $Privacy -or $Addresses -or $Legal -or $Linked -or $Delivery)){throw 'Choose one comparison family per invocation.'}
if($Delivery -and ($Security -or $Preferences -or $Privacy -or $Addresses -or $Legal -or $Linked)){throw 'Choose one comparison family per invocation.'}
if($Linked -and ($Security -or $Preferences -or $Privacy -or $Addresses -or $Legal)){throw 'Choose one comparison family per invocation.'}
if($Legal -and ($Security -or $Preferences -or $Privacy -or $Addresses)){throw 'Choose one comparison family per invocation.'}
if ($Security -and $Preferences) { throw 'Choose one comparison family per invocation.' }
if($Privacy -and ($Security -or $Preferences)) {throw 'Choose one comparison family per invocation.'}
if($Addresses -and ($Security -or $Preferences -or $Privacy)) {throw 'Choose one comparison family per invocation.'}
Add-Type -AssemblyName System.Drawing
$pairs = @(
  @('current','229543',$false), @('current-keyboard','229592',$true),
  @('reset','229642',$false), @('email','229685',$true),
  @('phone','229711',$true), @('new','229737',$true),
  @('changed','229791',$false)
)
if ($Security) {
  $pairs = @(
    @('devices','228297',$false), @('devices-expand','228259',$false), @('devices-sign-out-session','228335',$false),
    @('two-step','228387',$false), @('two-step-turn-off','228419',$false),
    @('two-step-password','228464',$false), @('two-step-password-keyboard','228515',$true)
  )
}
if ($Preferences) {
  $pairs = @(
    @('settings-body','227738',$false), @('settings-expand','227674-native',$false),
    @('appearance','229424',$false), @('language','229452',$false),
    @('sound-viewport','227906',$false), @('sound-expand','227803',$false)
  )
}
if($Privacy) {
  $pairs=@(@('privacy-viewport','228612',$false),@('privacy-expand','228568',$false),@('privacy-points','228656',$false))
}
if($Addresses) {
  $pairs=@(@('addresses','227315',$false),@('address-manual','227388',$false),@('address-details-unavailable-preview','227356',$false),@('address-map-unavailable','227330',$false))
}
if($Legal) { $pairs=@(@('legal-terms','226457',$false),@('legal-terms-expand','226598',$false),@('legal-privacy','226739',$false),@('legal-privacy-expand','226869',$false)) }
if($Linked) { $pairs=@(@('linked-accounts','226214',$false),@('linked-choose','226241',$false),@('linked-disconnect','226364',$false),@('linked-success','226335',$false)) }
$records = @()
if($Delivery) { $pairs=,@('shop-delivery','218188',$false) }
if($Preview) { $pairs=,@('address-details-preview-chrome','227356',$false) }
foreach ($pair in $pairs) {
  $name = $pair[0]
  $sourcePath = Join-Path $evidence ('source/' + $pair[1] + '.png')
  $runtimeName = $(if($Addresses -or $Delivery -or $Preview){'phase07-'}elseif($Privacy -or $Legal -or $Linked){'phase06-'} elseif ($Preferences) { 'phase04-' } elseif ($Security) { 'phase05-' } else { 'phase05-password-' }) + $name
  foreach ($extension in @('.png','.json')) {
    Copy-Item -LiteralPath (Join-Path $projectRoot ('build/product-verification/' + $runtimeName + $extension)) -Destination (Join-Path $evidence ('runtime/' + $runtimeName + $extension)) -Force
  }
  $runtimePath = Join-Path $evidence ('runtime/' + $runtimeName + '.png')
  $source = [Drawing.Image]::FromFile($sourcePath)
  $runtime = [Drawing.Image]::FromFile($runtimePath)
  try {
    if ($source.Width -ne 402 -or $runtime.Width -ne 402 -or $source.Height -ne $runtime.Height) { throw ('Unexpected reference capture size: ' + $runtimeName) }
    # Compare only app-owned pixels. Native keyboard/status/home chrome is not drawn by Flutter fixtures.
    $top = 54
    $bottom = if ($pair[2]) { 543 } else { $source.Height - 12 }
    $height = $bottom - $top
    $composite = [Drawing.Bitmap]::new(804,$height)
    $graphics = [Drawing.Graphics]::FromImage($composite)
    try {
      $sourceRect = [Drawing.Rectangle]::new(0,$top,402,$height)
      $graphics.DrawImage($source,[Drawing.Rectangle]::new(0,0,402,$height),$sourceRect,[Drawing.GraphicsUnit]::Pixel)
      $graphics.DrawImage($runtime,[Drawing.Rectangle]::new(402,0,402,$height),$sourceRect,[Drawing.GraphicsUnit]::Pixel)
      $outputName = $runtimeName + '-comparison.png'
      $composite.Save((Join-Path $evidence ('runtime/' + $outputName)),[Drawing.Imaging.ImageFormat]::Png)
      $records += [ordered]@{nodeId='23168:'+$pair[1].Split('-')[0];source='source/'+$pair[1]+'.png';runtime='runtime/'+$runtimeName+'.png';comparison='runtime/'+$outputName;sourceCrop=@(0,$top,402,$height);left='Figma';right='Flutter';acceptance='pending visual acceptance; dynamic server values, explicit disabled controls and cooldown states may differ'}
    } finally { $graphics.Dispose(); $composite.Dispose() }
  } finally { $source.Dispose(); $runtime.Dispose() }
}
$manifestName = if($Preview){'phase07-preview-comparisons.json'}elseif($Delivery){'phase07-delivery-comparisons.json'}elseif($Linked){'phase06-linked-comparisons.json'}elseif($Legal){'phase06-legal-comparisons.json'}elseif($Addresses){'phase07-address-comparisons.json'}elseif($Privacy){'phase06-privacy-comparisons.json'} elseif ($Preferences) { 'phase04-preferences-comparisons.json' } elseif ($Security) { 'phase05-security-comparisons.json' } else { 'phase05-password-comparisons.json' }
[ordered]@{date=(Get-Date).ToUniversalTime().ToString('yyyy-MM-dd');figmaAccess='read-only';nativeKeyboard='excluded from app pixel comparison; actual Android execution recorded separately';records=$records} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence $manifestName) -Encoding utf8
Write-Output ('Created '+$pairs.Count+' app-content comparisons: Figma left, Flutter right. No acceptance was inferred.')

