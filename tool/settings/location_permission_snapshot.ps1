# D-302: read-only PackageManager representation; no native operations here.
function ReadSettingsLocationPermission {
  param([string]$Dump, [string]$Permission, [int]$Api)
  if($Permission -notin @('ACCESS_COARSE_LOCATION','ACCESS_FINE_LOCATION')){throw 'Unsupported permission snapshot.'}
  $name = [regex]::Escape('android.permission.'+$Permission)
  $match = [regex]::Match($Dump, ($name+':\s*granted=(true|false),\s*flags=\[([^\]]*)\]'))
  if ($match.Success) {
    return @{granted=$match.Groups[1].Value -eq 'true';flags=(($match.Groups[2].Value -split '\|' | ForEach-Object {$_.Trim()} | Where-Object {$_} | Sort-Object) -join '|');encoding='explicit'}
  }
  # Android9 PermissionsState removes a denied/zero-flags default. Require a
  # declared permission and one complete installed user0 block. Never replace
  # malformed explicit records or missing newer-device metadata with defaults.
  $users = @([regex]::Matches($Dump, '(?m)^\s*User \d+:[^\r\n]*\binstalled='))
  $requested = [regex]::Match($Dump, '(?ms)requested permissions:\s*(.*?)\s*install permissions:')
  if ($Api -eq 28 -and $users.Count -eq 1 -and
      $Dump -match '(?m)^\s*User 0:[^\r\n]*installed=true' -and
      $Dump -match '(?m)^\s*runtime permissions:\s*$' -and
      $requested.Success -and $requested.Groups[1].Value -match ('(?m)^\s*'+$name+'\s*$') -and
      $Dump -notmatch ($name+':')) {
    return @{granted=$false;flags='';encoding='AOSP_API28_absent_default'}
  }
  return $null
}
