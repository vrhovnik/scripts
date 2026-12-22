# 📄 Office

[🏠 Repository home](../README.md) · [📂 Office folder](../Office/) · [🧪 Tests](#-tests)

[Export-ImagesFromWord.ps1](../Office/Export-ImagesFromWord.ps1) defines a function that extracts media from a `.docx` file and attempts to associate images with captions. It returns objects containing `Name`, `Figure`, `Caption`, and `FullName`.

## 📋 Prerequisites

PowerShell 7+. Microsoft Word is not required: the function reads the document as a ZIP archive and parses its XML.

## ⚡ Quick start

From the repository root, dot-source the script before calling the function:

```powershell
. .\Office\Export-ImagesFromWord.ps1
Export-ImagesFromWord -DocumentPath "C:\docs\report.docx" -Destination "C:\docs\images"
```

The script credits [Matthew Dowst's original article](https://www.dowst.dev/extracting-images-from-word/).

## 🧪 Tests

```powershell
Invoke-Pester -Path .\Office\tests\Office.Tests.ps1 -Output Detailed
```
