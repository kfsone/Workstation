& {
  $ScriptPath = Join-Path $WSHOME etc/Powershell.rc.d
  Get-ChildItem $ScriptPath -File *.rc.ps1 | Select-Object -Expand FullName | ForEach {
    if ($VerboseWorkstation) { Write-Host "-- + $_" }
    & $_
  }
}
