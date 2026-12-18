# Office Installer

Lightweight, no-bloat Microsoft Office installer. Pick the Office version and the apps you want, and it does the rest using the Office Deployment Tool.

## Quick Install

Open PowerShell and run:

```powershell
irm https://raw.githubusercontent.com/khan-debug/Office-professional-Plus_2021/main/install.ps1 | iex
```

The script asks for administrator permission (UAC) by itself if it needs it.

## How to Use

1. Run the command above.
2. **Choose a version:**
   - Office 2019 Pro Plus
   - Office 2021 Pro Plus *(default, press Enter)*
   - Office 2024 Pro Plus (LTSC)
   - Microsoft 365 Apps (latest, needs a subscription sign-in)
3. **Choose apps:** type numbers separated by commas (example: `1,2,4`), press Enter for all apps, or `0` for none.
4. **Extras:** answer `y` or `n` for Project Pro and Visio Pro.
5. *(Perpetual versions only)* Optionally enter a product key, or press Enter to skip.
6. Review the summary and confirm. The install starts.

## Available Apps

| # | App | Notes |
|---|-----|-------|
| 1 | Word | |
| 2 | Excel | |
| 3 | PowerPoint | |
| 4 | Outlook | |
| 5 | OneNote | |
| 6 | Access | |
| 7 | Publisher | 2019 / 2021 only |
| 8 | Skype for Business | |
| 9 | OneDrive | |
| 10 | Teams | |

Optional extras: **Project Professional** and **Visio Professional**.

Anything you don't select is left out of the install.

## What It Does

- Detects 32-bit or 64-bit Windows and installs the matching edition
- Installs in English (`en-us`)
- Keeps automatic updates enabled
- Removes older MSI-based Office installs
- Sets default save formats: Excel `.xlsx`, PowerPoint `.pptx`
- Cleans up all temporary installer files when finished

## Files

| File | Purpose |
|------|---------|
| `install.ps1` | The installer script |
| `setup.exe` | Office Deployment Tool |
| `README.md` | This file |
