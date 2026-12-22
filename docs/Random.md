# 🌤️ Random utilities

[🏠 Repository home](../README.md) · [📂 Random folder](../Random/) · [🧪 Tests](#-tests)

Small utilities for checking weather and speaking text.

| Script | Purpose | Requirements |
|---|---|---|
| [Get-WeatherInfo.ps1](../Random/Get-WeatherInfo.ps1) | Display weather from [wttr.in](https://wttr.in) | Internet access |
| [Speak-Text.ps1](../Random/Speak-Text.ps1) | Speak text using `System.Speech` | Windows and audio output |

## ⚡ Quick start

From the repository root with PowerShell 7+:

```powershell
.\Random\Get-WeatherInfo.ps1
.\Random\Speak-Text.ps1 -Text "The deployment has completed."
```

## 🧪 Tests

```powershell
Invoke-Pester -Path .\Random\tests\Random.Tests.ps1 -Output Detailed
```

Tests do not make network calls.
