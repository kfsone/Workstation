# Aliases for things that are missing on Windows
if ((Get-Command vim -erroraction ignore) -And -Not (Get-Command vi -erroraction ignore)) {
  Set-Alias vi vim
}
