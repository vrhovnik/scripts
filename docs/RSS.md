# 📰 RSS

[🏠 Repository home](../README.md) · [📂 RSS folder](../RSS/) · [🧪 Tests](#-tests)

[Read-Rss.ps1](../RSS/Read-Rss.ps1), alias `rr`, fetches a feed and displays the most recent items with their publication date, title, and link.

## 📋 Prerequisites

PowerShell 7+ and access to the feed URL.

## ⚡ Quick start

From the repository root:

```powershell
# Default Azure blog feed, last 10 items
.\RSS\Read-Rss.ps1

# Custom feed and item count
.\RSS\Read-Rss.ps1 -Link "https://devblogs.microsoft.com/powershell/feed/" -LastItemCount 3
```

`Link` selects the feed; `LastItemCount` controls how many items are returned.

## 🧪 Tests

```powershell
Invoke-Pester -Path .\RSS\tests\RSS.Tests.ps1 -Output Detailed
```

Functional tests use mocks rather than network calls.
