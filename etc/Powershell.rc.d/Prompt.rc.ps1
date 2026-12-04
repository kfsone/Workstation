# @return The current git branch, or the short commit hash for a detached HEAD.
# Reads .git/HEAD directly; spawning git costs ~100ms per prompt on Windows.
Function global:GetGitBranch () {
  $location = $executionContext.SessionState.Path.CurrentLocation
  if ($location.Provider.Name -ne 'FileSystem') { return "" }

  $dir = [System.IO.DirectoryInfo]$location.ProviderPath
  while ($dir) {
    $gitPath = Join-Path $dir.FullName '.git'
    if ([System.IO.Directory]::Exists($gitPath)) {
      $gitDir = $gitPath
    } elseif ([System.IO.File]::Exists($gitPath)) {
      # Worktree or submodule: .git is a file holding "gitdir: <path>".
      $line = [System.IO.File]::ReadAllText($gitPath).Trim()
      if ($line -notmatch '^gitdir:\s*(.+)$') { return "" }
      $gitDir = $Matches[1]
      if (-not [System.IO.Path]::IsPathRooted($gitDir)) { $gitDir = Join-Path $dir.FullName $gitDir }
    } else {
      $dir = $dir.Parent
      continue
    }

    $head = Join-Path $gitDir 'HEAD'
    if (-not [System.IO.File]::Exists($head)) { return "" }
    $ref = [System.IO.File]::ReadAllText($head).Trim()
    if ($ref -match '^ref:\s*refs/heads/(.+)$') { return $Matches[1] }
    return $ref.Substring(0, [Math]::Min(8, $ref.Length))
  }

  return ""
}

###############################################################################
# Change prompt to be two lines, unless an earlier profile already customized it.
# The stock prompt and this one both read CurrentLocation.
#
$local:ExistingPrompt = Get-Command Prompt -CommandType Function -ErrorAction Ignore
if (!$local:ExistingPrompt -or $local:ExistingPrompt.Definition -match 'CurrentLocation') {
Function global:Prompt {
  # Status line
  $location = "[$($executionContext.SessionState.Path.CurrentLocation)]"
  $branch = GetGitBranch
  if ($branch) {
    if ($branch -eq 'master' -or $branch -eq 'main' -or $branch -eq 'Trunk') {
      $branchtext = "`e[44m:${branch}:`e[0m "
    } else {
      $branchtext = "`e[45m|${branch}|`e[0m "
    }
  }

  # Prompt line
  $promptlevel = '>' * ($nestedPromptLevel + 1)

  # Return a string with status + prompt
  "${branchtext}${location}`n${promptlevel} "

  # See also:
  # .Link# http://go.microsoft.com/fwlink/?LinkID=225750
  # # .ExternalHelp System.Management.Automation.dll-help.xml
}
}
