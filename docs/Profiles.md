# ⚙️ Profiles

[🏠 Repository home](../README.md) · [📂 Profiles folder](../Profiles/)

[default-profile.ps1](../Profiles/default-profile.ps1) is an optional PowerShell profile template with navigation shortcuts, aliases, PSReadLine configuration, and optional prompt integrations. It is not loaded automatically.

## 📋 Prerequisites

PowerShell 7+ on Windows. Some shortcuts depend on external tools such as Git, `kubectl`, Azure CLI, or Windows Terminal; optional prompt modules include `posh-git`, `Terminal-Icons`, and `oh-my-posh`.

## ⚡ Quick start

Add a dot-source command to your `$PROFILE`, substituting your repository path:

```powershell
notepad $PROFILE
```

```powershell
. "C:\path\to\scripts\Profiles\default-profile.ps1" -ScriptsRepoPath "C:\path\to\scripts"
```

The `-ScriptsRepoPath` argument is optional. Reload the profile with `. $PROFILE`. See [about PowerShell profiles](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_profiles).
