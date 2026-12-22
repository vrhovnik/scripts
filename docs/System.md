# 🖥️ System

[🏠 Repository home](../README.md) · [📂 System folder](../System/) · [🧪 Tests](#-tests)

Utilities for script discovery, environment variables, file listings, and Windows administration.

## 📋 Prerequisites

PowerShell 7+. Several utilities are Windows-specific; some administrative operations require elevation. Individual tools may require external software such as `pdfinfo`, Winget, or Chocolatey.

## 🗂️ Scripts

| Script | Purpose |
|---|---|
| [Add-DirToSystemEnv.ps1](../System/Add-DirToSystemEnv.ps1) | Add directories to the current session's PATH |
| [Change-PowershellFolder.ps1](../System/Change-PowershellFolder.ps1) | Change the PowerShell starting folder |
| [Count-FilePages.ps1](../System/Count-FilePages.ps1) | Export PDF and DOCX page counts |
| [Get-EnvFromFile.ps1](../System/Get-EnvFromFile.ps1), [Get-EnvVars.ps1](../System/Get-EnvVars.ps1) | Load environment variables from files |
| [Get-FolderFilesCount.ps1](../System/Get-FolderFilesCount.ps1) | Count files and directories |
| [Get-FormattedItems.ps1](../System/Get-FormattedItems.ps1), [Get-MyFolderItem.ps1](../System/Get-MyFolderItem.ps1) | Display or sort directory entries |
| [Get-InstalledSoftware.ps1](../System/Get-InstalledSoftware.ps1) | List installed Windows software |
| [Get-ScriptCatalog.ps1](../System/Get-ScriptCatalog.ps1) | Discover scripts and export the catalog as JSON |
| [Get-UpTime.ps1](../System/Get-UpTime.ps1) | Report system uptime |
| [Get-WifiPassword.ps1](../System/Get-WifiPassword.ps1) | Display saved Wi-Fi passwords |
| [Initialize-ScriptPrerequisites.ps1](../System/Initialize-ScriptPrerequisites.ps1) | Check or install repository prerequisites |
| [Invoke-ScriptLauncher.ps1](../System/Invoke-ScriptLauncher.ps1) | Search, preview, and run catalog entries |
| [Max-Window.ps1](../System/Max-Window.ps1) | Maximize a process window |
| [Search-StartMenu.ps1](../System/Search-StartMenu.ps1) | Search Start Menu shortcuts |
| [Sync-TimeWithWindows.ps1](../System/Sync-TimeWithWindows.ps1) | Synchronize the Windows clock |
| [Update-Modules.ps1](../System/Update-Modules.ps1), [Update-Software.ps1](../System/Update-Software.ps1) | Update PowerShell modules or installed software |

## ⚡ Quick start

From the repository root:

```powershell
.\System\Initialize-ScriptPrerequisites.ps1
.\System\Get-ScriptCatalog.ps1 -AsJson
.\System\Invoke-ScriptLauncher.ps1 -Search "azure"
```

Use `Get-Help .\System\<script>.ps1 -Full` for script-specific usage.

## 🧪 Tests

```powershell
Invoke-Pester -Path .\System\tests\System.Tests.ps1 -Output Detailed
```
