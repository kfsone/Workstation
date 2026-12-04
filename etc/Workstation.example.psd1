# Per-machine settings for ~/Workstation. setup.ps1 copies this to etc/Workstation.psd1 (gitignored).
# An unset setting disables its features. Test-WSConfig validates paths.
# A leading '~' expands to $HOME.
@{
  # Source tree root containing github.com/<GithubUser>. Used by ghcd, GoHub and Tinker.
  # DevPath    = 'D:\Dev'
  # GithubUser = 'kfsone'

  # Go environment overrides.
  # GoRoot = 'C:\Program Files\Go'
  # GoPath = '~/go'

  # Fragment names in etc/Powershell.rc.d to skip, without '.rc.ps1'.
  # Disabled = @('Go', 'VsDev')
}
