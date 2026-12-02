# Windows Setup

Scripts and lists to rebuild my Windows PC: portable apps with Scoop, the rest with winget, and a tidy Start menu.

| File | What it does |
|---|---|
| [`install-scoop.ps1`](install-scoop.ps1) | Installs Scoop in `C:\Scoop`, the `main` and `extras` buckets and every app in `scoopfile.json`. Run it from a normal PowerShell, not as administrator. |
| [`scoopfile.json`](scoopfile.json) | List of Scoop apps and buckets. Also works with `scoop import scoopfile.json`. |
| [`install-winget.ps1`](install-winget.ps1) | Installs every app in `winget-packages.json` with `winget import`. |
| [`winget-packages.json`](winget-packages.json) | List of winget and Microsoft Store apps that are not on Scoop. |
| [`menu-start.ps1`](menu-start.ps1) | Sorts the Start menu: apps in the main folder, subfolders only for an app's tools. Removes broken shortcuts, duplicates and empty folders. `-Prova` only shows what would change; run it as administrator to fix the all-users folder too. |

```powershell
powershell -ExecutionPolicy Bypass -File .\install-scoop.ps1
powershell -ExecutionPolicy Bypass -File .\install-winget.ps1
powershell -ExecutionPolicy Bypass -File .\menu-start.ps1
```
