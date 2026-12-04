# Machine-local additions to the Workstation profile. Copy to etc/local.ps1 (gitignored).
# Runs last, in a child scope; declare functions and aliases global:.
#
#   Function global:Connect-Thing { ... }
#   Set-Alias -Scope Global thing Connect-Thing
