# 🧰 Codez: Developer Scripts

Utilities for updating repositories, building container images, cleaning .NET artifacts, and looking up command-line help.

[🏠 Repository home](../README.md) · [📂 Codez folder](../Codez/) · [🧪 Tests](#-tests) · [📚 Resources](#-resources)

## ⚡ Quick start

```powershell
# Pull Git repositories in immediate child folders
.\Get-PullFromGH.ps1 -RootFolderPath "C:\Work\GitHub" -DiscardChanges $false

# Remove bin and obj directories
.\Remove-ObjBin.ps1 -Path "C:\Work\MyProject"

# Search cheat.sh
.\Search-CheatSheet.ps1 -Query "git"
```

```bash
# Pull repositories in the current directory or a specified directory
bash Get-PullFromGH.sh
bash Get-PullFromGH.sh "/path/to/repositories"
```

Run these examples from the `Codez` directory, or use the path to each script.

## 🗂️ Script index

| Script | Alias | Purpose |
|---|---|---|
| [`Get-PullFromGH.ps1`](../Codez/Get-PullFromGH.ps1) | `gfgh` | Pull repositories in immediate child folders, with logging |
| [`Get-PullFromGH.sh`](../Codez/Get-PullFromGH.sh) | — | Pull immediate child repositories sequentially and summarize results |
| [`Compile-Containers.ps1`](../Codez/Compile-Containers.ps1) | `azcc` | Queue Azure Container Registry builds |
| [`Create-IISExpressCert.ps1`](../Codez/Create-IISExpressCert.ps1) | — | Replace an IIS Express certificate and bind HTTPS ports |
| [`Remove-ObjBin.ps1`](../Codez/Remove-ObjBin.ps1) | `rbo` | Recursively remove .NET `bin` and `obj` directories |
| [`Search-CheatSheet.ps1`](../Codez/Search-CheatSheet.ps1) | `cheat` | Query [cheat.sh](https://cheat.sh) |
| [`executecs.bat`](../Codez/executecs.bat) | — | Run a C# file using `dotnet run` |

## 📋 Prerequisites

| Tool | Used by |
|---|---|
| [PowerShell 7+](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell) | PowerShell scripts |
| [Git](https://git-scm.com/downloads) | Both repository pull scripts |
| Bash | `Get-PullFromGH.sh` and its integration test |
| [Az PowerShell](https://learn.microsoft.com/en-us/powershell/azure/install-az-ps) and [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) | `Compile-Containers.ps1` |
| [Pester](https://pester.dev/) | PowerShell tests |
| [.NET SDK](https://dotnet.microsoft.com/download) | `executecs.bat` |

## 🔄 Update Git repositories

### Bash: `Get-PullFromGH.sh`

Pulls each immediate child Git repository sequentially, including linked worktrees and hidden directories. Non-repositories are skipped, even when the parent directory is itself a Git repository. The final summary lists pulled, skipped, and failed directories and any recovery attempts.

```bash
bash Get-PullFromGH.sh "/path/to/repositories"
bash Get-PullFromGH.sh --help
```

The root defaults to the current directory. If a pull fails, the script stashes tracked and untracked changes, retries the pull, and restores the stash, even if the retry fails. If restoration conflicts, the stash is retained and the repository is reported as failed. Other repositories are still processed.

To discard tracked and untracked changes instead of stashing them on a failed pull, explicitly pass:

```bash
bash Get-PullFromGH.sh --discard-changes "/path/to/repositories"
```

The exit status is `0` when all pulls succeed, `1` when at least one pull or stash restoration fails, and `2` for invalid input or missing Git.

### PowerShell: `Get-PullFromGH.ps1`

Processes immediate child directories and appends output to `$HOME\Downloads\get-pullfromgh.log`. Use `-ShowLog` to open the log in Notepad.

```powershell
.\Get-PullFromGH.ps1 -RootFolderPath "C:\Work\GitHub" -DiscardChanges $false
.\Get-PullFromGH.ps1 -RootFolderPath "C:\Work\GitHub" -DiscardChanges $false -ShowLog
```

`-DiscardChanges` defaults to `$true`: on pull failure the script may run `git reset --hard` and `git clean -fd`. Set it to `$false` to avoid that behavior.

## 🐳 Build containers

`Compile-Containers.ps1` reads files in the specified folder and queues an Azure Container Registry build for each one. It uses Az PowerShell to find the registry and Azure CLI to submit builds.

```powershell
.\Compile-Containers.ps1
.\Compile-Containers.ps1 -ResourceGroupName "my-rg" -RegistryName "myregistry" `
    -FolderName "containers" -TagName "v1.0" -SourceFolder "src"
```

Defaults: resource group `monitoring-rg`, registry `acr-monitoring`, folder `containers`, tag `latest`, and source folder `src`.

## 🛠️ Other utilities

- **IIS Express certificate:** `.\Create-IISExpressCert.ps1` replaces an existing IIS Express development certificate and binds ports `44300`–`44399` on Windows.
- **Clean build artifacts:** `.\Remove-ObjBin.ps1 -Path "C:\Work\MyProject"` recursively removes `bin` and `obj` folders. Without `-Path`, it uses the current directory. Original concept: [Ardalis](https://ardalis.com/delete-bin-obj-folders-recursively/).
- **Command cheat sheets:** `.\Search-CheatSheet.ps1 -Query "pwsh"` retrieves output from [cheat.sh](https://cheat.sh).
- **C# execution:** `executecs.bat <path-to-csharp-file>` changes to the file's directory and invokes `dotnet run`.

## 🧪 Tests

From `Codez`:

```powershell
Invoke-Pester -Path .\tests\Codez.Tests.ps1 -Output Detailed
```

```bash
bash tests/Get-PullFromGH.Tests.sh
```

The Bash test uses temporary local Git repositories and does not require network access.

## 📚 Resources

- [Git pull documentation](https://git-scm.com/docs/git-pull)
- [Azure Container Registry Tasks](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-tasks-overview)
- [PowerShell documentation](https://learn.microsoft.com/en-us/powershell/)
