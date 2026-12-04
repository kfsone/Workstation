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

# Fragments are concatenated into one scriptblock; AMSI scans each compiled scriptblock,
# costing 20-100ms apiece under Malwarebytes. Fragments share one child scope, declare
# their functions and aliases global:, and avoid top-level return, $PSScriptRoot and
# scriptblocks (& {}, ForEach-Object, Where-Object).
$local:Disabled = @(Get-WSSetting Disabled @())
$local:Fragments = [System.Text.StringBuilder]::new()
foreach ($local:rc in [System.IO.Directory]::GetFiles((Join-Path $PSScriptRoot 'Powershell.rc.d'), '*.rc.ps1')) {
  $local:name = [System.IO.Path]::GetFileName($local:rc) -replace '\.rc\.ps1$'
  if ($local:Disabled -contains $local:name) {
    if ($VerboseWorkstation) { Write-Host "-- - $local:name (disabled)" }
    continue
  }
  if ($VerboseWorkstation) { Write-Host "-- + $local:name" }
  # '#>' closes a stray block comment and is otherwise a line comment.
  $local:quoted = $local:name -replace "'", "''"
  $null = $local:Fragments.Append("try {`n").Append([System.IO.File]::ReadAllText($local:rc)).
    Append("`n#>`n} catch { Write-Warning ('Workstation ${local:quoted}: ' + `$_.Exception.Message) }`n")
}
$null = $local:Fragments.Append("`$args[0].Value = `$true`n")

try {
  $local:Combined = [scriptblock]::Create($local:Fragments.ToString())
} catch {
  # Parse error: fall back to per-file loading so the other fragments still load.
  Write-Warning "Workstation: fragments failed to parse, loading one by one: $($_.Exception.Message)"
  $local:Combined = $null
  foreach ($local:rc in [System.IO.Directory]::GetFiles((Join-Path $PSScriptRoot 'Powershell.rc.d'), '*.rc.ps1')) {
    $local:name = [System.IO.Path]::GetFileName($local:rc) -replace '\.rc\.ps1$'
    if ($local:Disabled -contains $local:name) { continue }
    try { & $local:rc } catch { Write-Warning "Workstation ${local:name}: $($_.Exception.Message)" }
  }
}
if ($local:Combined) {
  $local:FragmentsDone = [ref]$false
  & $local:Combined $local:FragmentsDone
  if (!$local:FragmentsDone.Value) { Write-Warning "Workstation: a fragment used top-level return; later fragments were skipped" }
}

$local:LocalRC = Join-Path $PSScriptRoot 'local.ps1'
if ([System.IO.File]::Exists($local:LocalRC)) {
  if ($VerboseWorkstation) { Write-Host "-- + local.ps1" }
  & $local:LocalRC
}

Function global:Load-KfsoneScripts {
  & (Join-Path $global:WSHome 'etc/powershellrc.ps1')
}
