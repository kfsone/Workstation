# Aliases for things that are missing on Windows

# Executable lookup on PATH; Get-Command costs 30-100ms at startup.
$local:FindExe = {
  Param([String] $Name)
  $exts = if ($IsWindows) { '.exe', '.cmd', '.bat' } else { '' }
  foreach ($dir in $env:PATH.Split([System.IO.Path]::PathSeparator)) {
    if (!$dir) { continue }
    foreach ($ext in $exts) {
      if ([System.IO.File]::Exists([System.IO.Path]::Combine($dir, $Name + $ext))) { return $true }
    }
  }
  $false
}

if ((& $local:FindExe vim) -And -Not (& $local:FindExe vi)) {
  Set-Alias -Scope Global vi vim
}
