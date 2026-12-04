# Go environment and GoCD.
# Settings: GoRoot, GoPath, GithubUser.

$local:GoRoot = Get-WSSetting GoRoot
if ($local:GoRoot) { $env:GOROOT = $local:GoRoot }

$local:GoPath = Get-WSSetting GoPath
if ($local:GoPath) { $env:GOPATH = $local:GoPath }

# Changes to the first matching project folder under $GOPATH/src, or github.com/<GithubUser> by default.
Function global:GoCD {
  Param([String] $Project)

  if (!$env:GOPATH) { throw "GOPATH isn't set; set GoPath in $(Join-Path $global:WSHome etc/Workstation.psd1)" }
  $src = Join-Path $env:GOPATH src
  if (!(Test-Path $src)) { throw "No such folder: $src" }

  $user = Get-WSSetting GithubUser 'kfsone'
  if (!$Project) {
    Set-Location -ErrorAction Stop (Join-Path $src "github.com/$user")
    return
  }

  foreach ($base in "github.com/$user", "nibble.home.kfs.org/oliver", "nibble.home.kfs.org", "github.com") {
    $candidate = Join-Path (Join-Path $src $base) $Project
    if (Test-Path $candidate) {
      Set-Location $candidate
      return
    }
  }
  Set-Location -ErrorAction Stop (Join-Path $src $Project)
}
