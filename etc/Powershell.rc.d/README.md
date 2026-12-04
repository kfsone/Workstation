# kfsone's PowerShell fragments

Author: Oliver 'kfsone' Smith <oliver@kfs.org>

`etc/powershellrc.ps1` concatenates each `*.rc.ps1` here in name order and runs the result as one
scriptblock. Other files are not loaded. AMSI scans every scriptblock compiled at startup; on a machine
with Malwarebytes each scan costs 20-100ms.

Fragments share one child scope, each wrapped in `try`. Declare functions and aliases global:

```powershell
Function global:Do-Thing { ... }
Set-Alias -Scope Global thing Do-Thing
```

Conventions:

- Read settings with `Get-WSSetting Name [Default]`. An unset setting disables the feature without a warning.
- No disk access or external programs at load time. Functions validate paths when called.
- No scriptblocks at load time (`& {}`, `ForEach-Object`, `Where-Object`); use `foreach`. Function bodies are fine.
- No top-level `return`, `Param` or `using`; wrap conditional fragments in `if`. A top-level `return` skips later
  fragments with a warning. A parse error falls back to per-file loading with a warning.
- `$PSScriptRoot` is empty; use `$global:WSHome`.
- Prefix load-time variables with `local:` and the fragment name's theme; fragments share a scope.
- `Disabled = @('Name')` in `etc/Workstation.psd1` skips a fragment on one machine.
- `Load-KfsoneScripts` reloads the fragments. `Test-WSConfig` validates the settings.
