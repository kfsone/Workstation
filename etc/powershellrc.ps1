# kfsone's PowerShell profile script.
# Author: Oliver 'kfs1' Smith <oliver@kfs.org>
# License: Public
#
# Invoke from $PROFILE (setup.ps1 adds this):
#
#   & "$HOME/Workstation/etc/powershellrc.ps1"
#
# etc/Workstation.psd1: per-machine settings, gitignored. Template: Workstation.example.psd1.
# etc/local.ps1: machine-local additions, gitignored. Template: local.example.ps1.
# $VerboseWorkstation = $true: logs each step.

[CmdletBinding()]
Param()

$global:WSHome = Split-Path $PSScriptRoot -Parent
$env:WSHOME = $global:WSHome
if ($VerboseWorkstation) { Write-Host "== WSHome: $global:WSHome" }

# Per-machine settings; empty when the file is absent.
$global:WSConfig = @{}
$local:ConfigFile = Join-Path $PSScriptRoot 'Workstation.psd1'
if ([System.IO.File]::Exists($local:ConfigFile)) {
  try {
    $global:WSConfig = Import-PowerShellDataFile $local:ConfigFile
  } catch {
    Write-Warning "Workstation: couldn't read ${local:ConfigFile}: $($_.Exception.Message)"
  }
}

# @return The setting with a leading '~' expanded to $HOME, or $Default if unset.
Function global:Get-WSSetting {
  Param([Parameter(Mandatory)][String] $Name, $Default = $null)
  $value = $global:WSConfig[$Name]
  if ($null -eq $value -or $value -eq '') { return $Default }
  if ($value -is [String] -and $value -match '^~(?=$|[\\/])') { $value = $HOME + $value.Substring(1) }
  $value
}

# Reports unknown settings, missing paths and unknown Disabled entries.
Function global:Test-WSConfig {
  $file = Join-Path $global:WSHome etc/Workstation.psd1
  if (![System.IO.File]::Exists($file)) { Write-Host "No $file"; return }
  $known = 'DevPath', 'GithubUser', 'GoRoot', 'GoPath', 'Disabled'
  foreach ($key in $global:WSConfig.Keys) {
    if ($known -notcontains $key) { Write-Warning "Unknown setting '$key'"; continue }
    $value = Get-WSSetting $key
    if ($key -match '(Path|Root)$') {
      $ok = Test-Path $value
      Write-Host ("{0,-10} {1,-6} {2}" -f $key, $(if ($ok) { 'ok' } else { 'MISSING' }), $value)
    } else {
      Write-Host ("{0,-10} {1,-6} {2}" -f $key, '', ($value -join ', '))
    }
  }
  $fragments = [System.IO.Directory]::GetFiles((Join-Path $global:WSHome etc/Powershell.rc.d), '*.rc.ps1') |
    ForEach-Object { [System.IO.Path]::GetFileName($_) -replace '\.rc\.ps1$' }
  foreach ($name in @(Get-WSSetting Disabled @())) {
    if ($fragments -notcontains $name) { Write-Warning "Disabled: no fragment named '$name'" }
  }
}

# Fragments run in a child scope and declare their functions and aliases global:.
$local:Disabled = @(Get-WSSetting Disabled @())
foreach ($local:rc in [System.IO.Directory]::GetFiles((Join-Path $PSScriptRoot 'Powershell.rc.d'), '*.rc.ps1')) {
  $local:name = [System.IO.Path]::GetFileName($local:rc) -replace '\.rc\.ps1$'
  if ($local:Disabled -contains $local:name) {
    if ($VerboseWorkstation) { Write-Host "-- - $local:name (disabled)" }
    continue
  }
  if ($VerboseWorkstation) { Write-Host "-- + $local:name" }
  & $local:rc
}

$local:LocalRC = Join-Path $PSScriptRoot 'local.ps1'
if ([System.IO.File]::Exists($local:LocalRC)) {
  if ($VerboseWorkstation) { Write-Host "-- + local.ps1" }
  & $local:LocalRC
}

Function global:Load-KfsoneScripts {
  & (Join-Path $global:WSHome 'etc/powershellrc.ps1')
}
