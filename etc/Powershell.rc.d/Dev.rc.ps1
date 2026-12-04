# ghcd, GoHub and Tinker: navigation within DevPath.
# Settings: DevPath, GithubUser.

$local:DevPath = Get-WSSetting DevPath
$local:GithubUser = Get-WSSetting GithubUser 'kfsone'

if ($local:DevPath) {
  $env:DEV_PATH = $local:DevPath
  $env:GITHUB_ROOT = $local:DevPath
  $env:GITHUB_PATH = Join-Path $local:DevPath github.com
  $env:GITHUB_CD = Join-Path $env:GITHUB_PATH $local:GithubUser
  $env:TINKER_PATH = Join-Path $env:GITHUB_CD tinker
}

# @return DevPath. Throws if it is unset or missing.
Function global:Get-DevPath {
  $path = Get-WSSetting DevPath
  if (!$path) { throw "DevPath isn't configured; set it in $(Join-Path $global:WSHome etc/Workstation.psd1)" }
  if (!(Test-Path $path)) { throw "DevPath '$path' (from Workstation.psd1) doesn't exist" }
  $path
}

# Changes to the first matching project folder under DevPath, or github.com/<GithubUser> by default.
Function global:ghcd {
  Param([String] $Project)

  $root = Get-DevPath
  $user = Get-WSSetting GithubUser 'kfsone'
  if (!$Project) {
    Set-Location -ErrorAction Stop (Join-Path $root "github.com/$user")
    return
  }

  foreach ($base in "github.com/$user", "nibble.home.kfs.org/oliver", "nibble.home.kfs.org", "github.com") {
    $candidate = Join-Path (Join-Path $root $base) $Project
    if (Test-Path $candidate) {
      Set-Location $candidate
      return
    }
  }
  Set-Location -ErrorAction Stop $Project
}

# Changes to DevPath/github.com/<User>/<Project>. -Create makes missing folders and runs git init.
Function global:GoHub {
  Param(
    [Parameter(Mandatory=$true)]
    [String] $Project,
    [String] $User = (Get-WSSetting GithubUser 'kfsone'),
    [Switch] $Create
  )

  $userPath = Join-Path (Get-DevPath) "github.com/$User"
  if (-Not(Test-Path $userPath)) {
    if (!$Create) {
      Write-Error "No such user folder: $userPath"
      return
    }
    New-Item -ItemType Directory $userPath -ErrorAction Stop | Out-Null
  }

  $projectPath = Join-Path $userPath $Project
  if (-Not(Test-Path $projectPath)) {
    if (!$Create) {
      Write-Error "No such project folder: $projectPath"
      return
    }
    New-Item -ItemType Directory $projectPath -ErrorAction Stop | Out-Null
    git -C $projectPath init
  }

  Set-Location $projectPath
}

Function global:Tinker {
  Param([String] $Language = "python")
  $user = Get-WSSetting GithubUser 'kfsone'
  Set-Location -ErrorAction Stop (Join-Path (Get-DevPath) "github.com/$user/tinker/$Language")
}
