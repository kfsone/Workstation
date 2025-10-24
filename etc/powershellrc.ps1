# kfsone's Powershell Profile Script
# Author: Oliver 'kfs1' Smith <oliver@kfs.org>
# License: Public
#
# This file expects to live in ~/etc/ as "powershellrc.ps1".
#
# To use, source from your $profile script, e.g
#
#  [PS]> Out-File $profile ". ~/etc/powershellrc.ps1"

[CmdletBinding()]
Param()


# Locate the "Workstation home"
if (!$global:WSHome) {
  if ($env:WSHOME -And (Test-Path "$env:WSHOME")) {
    $global:WSHome = $env:WSHOME
  } else {
    ForEach ($local:path in "${HOME}","${HOME}/.local","$env:LOCAL_APPDATA") {
      if ($local:path) {
        ForEach ($local:folder in "Workstation",".Workstation") {
          $local:candidate = Join-Path $path $folder
          if (Test-Path "${candidate}") {
            $global:WSHome = $candidate
            break
          }
        }
        if ($global:WSHome) { break }
      }
    }
    if (!$global:WSHome) {
      Throw "Could not locate `$WSHome Workstation folder"
    }
  }
}
$env:WSHOME = [String]$global:WSHome
if ($VerboseWorkstation) { Write-Host "== WSHome: $global:WSHome" }

# If the kfsone powershell rc directory is present, invoke the loader.
$local:KfsoneRC = "${global:WSHome}/etc/Powershell.rc.d/LOADER.ps1"
if (Resolve-Path $local:KfsoneRC -ErrorAction SilentlyContinue) {
  # Run the scripts
  if ($VerboseWorkstation) { Write-Host "-- Running KfsoneRC" }
  & $local:KfsoneRC

  # Define a function to make it easy to reload the scripts
  Function global:Load-KfsoneScripts { 
    & $Loader
  }
}

$local:LocalRC = "${HOME}/etc/localpowershellrc.ps1"
if (Resolve-Path $local:LocalRC -ErrorAction SilentlyContinue) {
  & $local:LocalRC
}

