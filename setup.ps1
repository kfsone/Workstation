# Machine setup for ~/Workstation. Re-runnable.
[CmdletBinding()]
Param()

$ErrorActionPreference = 'Stop'
# Global: Shim.rc.ps1's Build-Shim reads $global:WSHome.
$WSHome = $global:WSHome = $PSScriptRoot
$etc = Join-Path $WSHome etc

$config = Join-Path $etc Workstation.psd1
if (!(Test-Path $config)) {
  Copy-Item (Join-Path $etc Workstation.example.psd1) $config
  Write-Host "Created ${config}; edit it for this machine."
}

# $PROFILE hook, with a $HOME-relative path where possible.
$rc = Join-Path $etc powershellrc.ps1
if ($rc.StartsWith($HOME)) { $rc = '$HOME' + $rc.Substring($HOME.Length) }
$hook = "& `"$rc`""
$profileDir = Split-Path $PROFILE
if (!(Test-Path $profileDir)) { New-Item -ItemType Directory $profileDir | Out-Null }
if (!(Test-Path $PROFILE) -or !(Select-String -Quiet -SimpleMatch 'powershellrc.ps1' $PROFILE)) {
  Add-Content $PROFILE "`n# Workstation profile (~/Workstation)`n$hook"
  Write-Host "Added Workstation hook to $PROFILE"
}

if ($IsWindows) {
  $bin = Join-Path $HOME bin
  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
  if (($userPath -split ';') -notcontains $bin) {
    [Environment]::SetEnvironmentVariable('PATH', (@($bin) + ($userPath -split ';' | Where-Object { $_ })) -join ';', 'User')
    $env:PATH = "$bin;$env:PATH"
    Write-Host "Added $bin to the user PATH"
  }

  if (!(Test-Path (Join-Path $bin shim.exe))) {
    & (Join-Path $etc Powershell.rc.d/Shim.rc.ps1)
    Write-Host "Built $(Build-Shim -ShimDir $bin)"
  }

  $vim = Join-Path $env:ProgramFiles vim/vim.exe
  if (Test-Path $vim) {
    foreach ($name in 'vim', 'vi') {
      if (!(Test-Path (Join-Path $bin "$name.exe"))) {
        & (Join-Path $etc Powershell.rc.d/Shim.rc.ps1)
        Write-Host "Created $(New-Shim -Name $name -Target $vim -ShimDir $bin)"
      }
    }
  }
}

Copy-Item (Join-Path $WSHome config/home/vimrc) (Join-Path $HOME .vimrc)

git config --global user.email 'oliver@kfs.org'
git config --global user.name "Oliver 'kfsone' Smith"
git config --global core.attributesFile (Join-Path $etc gitattributes)
