# New-Shim and Build-Shim: exe shims in ~/bin, built from src/shim/shim.cs.
if (!$IsWindows) { return }

# Compiles shim.cs to <ShimDir>/shim.exe with the .NET Framework compiler.
# @return The shim.exe path.
Function global:Build-Shim {
  Param([String] $ShimDir = (Join-Path $HOME bin))

  $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
  if (!(Test-Path $csc)) { throw "No .NET Framework compiler at $csc" }
  $source = Join-Path $PSScriptRoot ../../src/shim/shim.cs
  New-Item -ItemType Directory -Force $ShimDir | Out-Null
  $out = Join-Path $ShimDir shim.exe
  & $csc /nologo /optimize /target:exe "/out:$out" $source
  if ($LASTEXITCODE) { throw "csc failed with exit code $LASTEXITCODE" }
  $out
}

# Creates <Name>.exe and <Name>.shim in ShimDir to run Target. Builds shim.exe if it is missing.
Function global:New-Shim {
  Param(
    [Parameter(Mandatory)][String] $Name,
    [Parameter(Mandatory)][String] $Target,
    [String] $ShimDir = (Join-Path $HOME bin),
    [Switch] $Force
  )

  if (!(Test-Path -PathType Leaf $Target)) { throw "No such target: $Target" }
  $Target = (Resolve-Path $Target).ProviderPath
  $base = $Name -replace '\.exe$'
  if ($base -eq 'shim') { throw "'shim' is the shim template's own name" }

  $exe = Join-Path $ShimDir "$base.exe"
  $shim = Join-Path $ShimDir "$base.shim"
  if (!$Force) {
    foreach ($path in $exe, $shim) {
      if (Test-Path $path) { throw "$path exists; use -Force to overwrite" }
    }
  }

  $template = Join-Path $ShimDir shim.exe
  if (!(Test-Path $template)) { $null = Build-Shim -ShimDir $ShimDir }
  Copy-Item -Force $template $exe
  [System.IO.File]::WriteAllText($shim, "$Target`n")
  Get-Item $exe
}
