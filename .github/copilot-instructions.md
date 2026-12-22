# Copilot Instructions

## Repository overview

This is a Windows-focused collection of standalone PowerShell 7+ utilities. The repository is organized into topic folders (`Azure`, `Codez`, `Containers`, `Office`, `Random`, `RSS`, `System`, `Kubernetes`, `Profiles`) rather than as a packaged application or module.

Most files are executable entry points. Use `System\Get-ScriptCatalog.ps1` to discover runnable files and `System\Invoke-ScriptLauncher.ps1` to search and execute them interactively. The catalog also feeds the launcher UI and must remain independent of tests and external services.

There is no build system or packaging step. Changes are to scripts, help text, folder READMEs, or Pester tests.

## Build and validation

Run commands from the repository root in PowerShell 7.

```powershell
# Check repository prerequisites
.\System\Initialize-ScriptPrerequisites.ps1

# Install missing modules and Azure CLI
.\System\Initialize-ScriptPrerequisites.ps1 -InstallMissingModules -InstallAzureCli

# Run one test file
Invoke-Pester -Path .\Azure\tests\Azure.Tests.ps1 -Output Detailed

# Run one Describe block in a test file
Invoke-Pester -Path .\Azure\tests\Azure.Tests.ps1 -Output Detailed -Filter "Connect-RemoteToVM.ps1"

# Run the complete Pester suite
Invoke-Pester -Path .\Azure\tests, .\Codez\tests, .\Containers\tests, .\Office\tests, .\RSS\tests, .\Random\tests, .\System\tests -Output Normal
```

Pester tests validate PowerShell syntax, parameters, comment-based help, and selected functional behavior. They use temporary files or mocks and do not require Azure credentials or external network services. Docker and Azure operations may require the corresponding local tool, authentication, and environment.

There is no repository lint configuration or PSScriptAnalyzer configuration. Do not add a build/lint command that is not already supported by the repository.

## High-level architecture

- Topic folders contain the implementation scripts. Each folder has a README describing its scripts and usually a `tests\` Pester file.
- `System\Get-ScriptCatalog.ps1` recursively scans supported script extensions, excludes test folders by default, extracts PowerShell `.SYNOPSIS` help, and emits objects or JSON.
- `System\Invoke-ScriptLauncher.ps1` consumes that catalog, supports name/path/synopsis filtering, previews help, and dispatches supported executables.
- Azure scripts should use Az module cmdlets and assume `Connect-AzAccount` has already established authentication. Microsoft Graph scripts may use `Microsoft.Graph` cmdlets.
- The repository can be added to `PATH` with `System\Add-DirToSystemEnv.ps1`; scripts in subfolders should then remain callable by name.
- Some scripts expose functions instead of running as standalone entry points. For example, dot-source `Office\Export-ImagesFromWord.ps1` before calling `Export-ImagesFromWord`.

## Script conventions

- Use PowerShell 7+ syntax and Windows paths. The repository is Windows-oriented even though individual scripts may also work cross-platform.
- Every `.ps1` entry-point script needs comment-based help with at least `.SYNOPSIS` and `.EXAMPLE`. Include `.DESCRIPTION` and relevant `.PARAMETER` sections for public or complex scripts.
- The synopsis is parsed by `Get-ScriptCatalog.ps1`, so keep the first synopsis text concise and on the line immediately associated with `.SYNOPSIS`.
- Use `[CmdletBinding()]` and typed parameters with `[Parameter()]` metadata where applicable. Preserve existing `-ParameterName` naming and aliases.
- Add a `[Alias(...)]` only for a genuinely frequent or established short command. Existing examples include `rr`, `rbo`, `cndb`, and `gfi`.
- Use `Write-Verbose` for diagnostics and `Write-Output` or pipeline objects for user-visible results. Avoid `Write-Host` in reusable scripts.
- Keep Azure authentication external: do not embed `Connect-AzAccount` or credentials in scripts.
- Preserve `Set-StrictMode` and existing error/exit behavior when modifying scripts that already use it.
- Do not store passwords, connection strings, tokens, or personal machine paths in source. Account for environment variables and transcripts that may contain secrets.

## Testing patterns

- Add or update the Pester file in the relevant topic folder rather than creating a repository-wide test harness.
- Test files commonly use the AST to validate syntax and parameter names. Use `Describe`, `Context`, and `It -ForEach` consistently with nearby tests.
- Functional tests should use temporary directories/files and mock external commands or services when practical. Restore environment variables and remove temporary files in `AfterAll`.
- For a new script, include at least:
  - syntax validation under the folder's `"Script Syntax Validation"` Describe block,
  - parameter and comment-help checks,
  - focused functional behavior that does not require live cloud/container services.
- When changing `Get-ScriptCatalog.ps1` or `Invoke-ScriptLauncher.ps1`, test catalog filtering, extensions, synopsis extraction, and launcher behavior in the System test file.

## Repository-specific examples

- `Containers\New-Database.ps1` is invoked as `New-Database.ps1 -DatabaseName "Name" -SaPwd "Password"` or through alias `cndb`. It validates SQL password policy before `docker run`, supports `-Overwrite`, executes optional SQL scripts, stores a user environment variable named `<DatabaseName>_ConnectionString`, and writes a transcript.
- `Office\Export-ImagesFromWord.ps1` defines `Export-ImagesFromWord`; dot-source the file before invoking the function. It extracts media from the DOCX ZIP package and uses `word/document.xml` for captions.
- `RSS\Read-Rss.ps1` is alias `rr`, fetches RSS through `Invoke-RestMethod`, and sorts published dates before limiting output.
- `Profiles\default-profile.ps1` is a profile template, not an automatically loaded profile. It supports an optional `-ScriptsRepoPath` and should remain reusable across machines.

## Prerequisites

Required modules: `Az`, `Microsoft.Graph`, and `Pester`. Optional tools include `az`, Docker, `kubectl`, `winget`, and Chocolatey. Use `System\Initialize-ScriptPrerequisites.ps1` to inspect or install these prerequisites.
