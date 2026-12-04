# kfsone's PowerShell fragments

Author: Oliver 'kfsone' Smith <oliver@kfs.org>

`etc/powershellrc.ps1` runs each `*.rc.ps1` here in name order. Other files are not loaded.

Fragments run in a child scope. Declare functions and aliases global:

```powershell
Function global:Do-Thing { ... }
Set-Alias -Scope Global thing Do-Thing
```

Conventions:

- Read settings with `Get-WSSetting Name [Default]`. An unset setting disables the feature without a warning.
- No disk access or external programs at load time. Functions validate paths when called.
- `Disabled = @('Name')` in `etc/Workstation.psd1` skips a fragment on one machine.
- `Load-KfsoneScripts` reloads the fragments. `Test-WSConfig` validates the settings.
