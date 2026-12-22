# 🐳 Containers

[🏠 Repository home](../README.md) · [📂 Containers folder](../Containers/) · [🧪 Tests](#-tests)

Create a SQL Server database in a Docker container with [New-Database.ps1](../Containers/New-Database.ps1), alias `cndb`. The script validates the SA password, creates a container, optionally runs an initialization script, and stores a user environment variable named `<DatabaseName>_ConnectionString`.

## 📋 Prerequisites

PowerShell 7+ and a running [Docker Desktop or Docker Engine](https://docs.docker.com/). The SA password must contain 8–128 characters from at least three categories: uppercase, lowercase, digits, and symbols.

## ⚡ Quick start

Run from the repository root, replacing the example password with your own:

```powershell
.\Containers\New-Database.ps1 -DatabaseName "MyDb" -SaPwd "MySecure@Pwd1"
.\Containers\New-Database.ps1 -DatabaseName "MyDb" -InstanceName "sql1" -HostPort 1434 -SaPwd "MySecure@Pwd1" -Overwrite
```

Use `-PathToSqlScript` to run a SQL file after creation. See `Get-Help .\Containers\New-Database.ps1 -Full` for options.

## 🧪 Tests

```powershell
Invoke-Pester -Path .\Containers\tests\Containers.Tests.ps1 -Output Detailed
```

Password-policy tests do not require Docker. See [SQL Server on Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker).
