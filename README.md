# Office Professional Plus 2021 & Project Professional 2021 Installer

Automated installation setup using the Office Deployment Tool (`setup.exe`), `Configuration.xml`, and `install.ps1`.

## Configuration Overview

- **Architecture:** 64-bit (`OfficeClientEdition="64"`)
- **Update Channel:** `PerpetualVL2021` (Automatic updates enabled)
- **Language:** English (`en-us`)
- **Products Included:**
  - **Office Professional Plus 2021 Volume** (`ProPlus2021Volume`)
  - **Project Professional 2021 Volume** (`ProjectPro2021Volume`)
- **Additional Options:**
  - Removes older MSI-based Office installations (`<RemoveMSI />`)
  - Sets `AUTOACTIVATE` to `1` and `FORCEAPPSHUTDOWN` to `FALSE`
  - Applies user format defaults for Excel (`defaultformat = 51`, `.xlsx`) and PowerPoint (`defaultformat = 27`, `.pptx`)

## What Apps Will Be Installed

Based on `ProPlus2021Volume` and `ProjectPro2021Volume` with **Access**, **Lync** (Skype for Business), **OneDrive**, and **Publisher** excluded in `Configuration.xml`:

### Included Apps
- **Word**
- **Excel**
- **PowerPoint**
- **Outlook**
- **Project** (Project Professional 2021)

### Excluded Apps
- **Access** (`<ExcludeApp ID="Access" />`)
- **Lync / Skype for Business** (`<ExcludeApp ID="Lync" />`)
- **OneDrive** (`<ExcludeApp ID="OneDrive" />`)
- **Publisher** (`<ExcludeApp ID="Publisher" />`)

*(Note: Depending on your `Configuration.xml` product definitions, OneNote may or may not be included unless explicitly excluded or configured otherwise.)*

## How to Install (Order of Steps)

1. **Open PowerShell as Administrator**
   - Press `Win`, type **PowerShell**, right-click **Windows PowerShell** (or **Terminal**), and select **Run as administrator**.

2. **Run the One-Line Install Command**
   - Paste and run the following command in PowerShell to download the repository files to `C:\OfficeInstall` and start the installation using `Configuration.xml`:

   ```powershell
   irm [https://raw.githubusercontent.com/khan-debug/Office-professional-Plus_2021/main/install.ps1](https://raw.githubusercontent.com/khan-debug/Office-professional-Plus_2021/main/install.ps1) | iex
