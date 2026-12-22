# ☁️ Azure

[🏠 Repository home](../README.md) · [📂 Azure folder](../Azure/) · [🧪 Tests](#-tests)

Utilities for Azure virtual machines, networking, Application Insights, identity, and Microsoft Graph.

## 📋 Prerequisites

Use PowerShell 7+ and install [Az PowerShell](https://learn.microsoft.com/en-us/powershell/azure/install-az-ps) and/or the [Microsoft Graph SDK](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation), as needed. Sign in with `Connect-AzAccount` before running Az commands; Graph scripts may prompt for their own connection.

## 🗂️ Scripts

| Script | Purpose |
|---|---|
| [Connect-RemoteToVM.ps1](../Azure/Connect-RemoteToVM.ps1) | Connect to a VM using PowerShell remoting; optionally start it |
| [Create-AzureAdApplication.ps1](../Azure/Create-AzureAdApplication.ps1) | Interactively register an application |
| [Enable-PSRemote.ps1](../Azure/Enable-PSRemote.ps1) | Enable VM remoting and optionally connect |
| [Get-Admins.ps1](../Azure/Get-Admins.ps1) | List subscription administrators and role assignments |
| [Get-AppInsightsTypes.ps1](../Azure/Get-AppInsightsTypes.ps1) | Identify Application Insights ingestion types |
| [Get-AppSecurityKeyExpiration.ps1](../Azure/Get-AppSecurityKeyExpiration.ps1) | Find expiring application credentials |
| [Get-IpAddressesFromServiceTag.ps1](../Azure/Get-IpAddressesFromServiceTag.ps1) | Look up service-tag IP ranges |
| [Get-VmNSG.ps1](../Azure/Get-VmNSG.ps1) | Inspect a VM's network security group |
| [Install-AZCLI.ps1](../Azure/Install-AZCLI.ps1) | Install Azure CLI on Windows |
| [Send-Email.ps1](../Azure/Send-Email.ps1) | Send email using Microsoft Graph |
| [Set-ApplicationInsightRetention.ps1](../Azure/Set-ApplicationInsightRetention.ps1) | Set Application Insights retention |
| [Start-Machine.ps1](../Azure/Start-Machine.ps1) | Start an Azure VM |

## ⚡ Quick start

Run from the repository root after signing in:

```powershell
Connect-AzAccount
.\Azure\Start-Machine.ps1 -VmName "MyVM" -ResourceGroupName "MyRG"
.\Azure\Get-AppInsightsTypes.ps1 -SubscriptionId "<subscription-id>"
```

For detailed parameters, use `Get-Help .\Azure\<script>.ps1 -Full`.

## 🧪 Tests

```powershell
Invoke-Pester -Path .\Azure\tests\Azure.Tests.ps1 -Output Detailed
```

Tests do not require a live Azure subscription. See [Azure PowerShell](https://learn.microsoft.com/en-us/powershell/azure/) and [Microsoft Graph PowerShell](https://learn.microsoft.com/en-us/powershell/microsoftgraph/overview) for service documentation.
