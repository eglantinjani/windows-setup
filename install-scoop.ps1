# Installa Scoop in C:\Scoop e tutte le app di scoopfile.json.
# Esegui in una PowerShell NORMALE (NON come amministratore), dalla cartella del repo:
#   powershell -ExecutionPolicy Bypass -File .\install-scoop.ps1
$ErrorActionPreference = 'Stop'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) { throw "Scoop va installato come utente normale: apri una PowerShell NON da amministratore." }

# 1) Cartella di Scoop: C:\Scoop (variabile utente SCOOP)
$env:SCOOP = 'C:\Scoop'
[Environment]::SetEnvironmentVariable('SCOOP', $env:SCOOP, 'User')
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# 2) Scoop
if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
  Invoke-RestMethod get.scoop.sh | Invoke-Expression
}

# 3) git (serve a Scoop per i bucket) e bucket
scoop install git
foreach ($b in (Get-Content "$PSScriptRoot\scoopfile.json" -Raw | ConvertFrom-Json).buckets) {
  if (-not (scoop bucket list | Where-Object Name -eq $b.Name)) { scoop bucket add $b.Name $b.Source }
}

# 4) App, una alla volta (se una fallisce le altre proseguono)
$ErrorActionPreference = 'Continue'
foreach ($a in (Get-Content "$PSScriptRoot\scoopfile.json" -Raw | ConvertFrom-Json).apps) {
  Write-Host "==> $($a.Source)/$($a.Name)" -ForegroundColor Cyan
  scoop install "$($a.Source)/$($a.Name)"
}
scoop list
Write-Host "`nFatto. Apri una NUOVA PowerShell per avere il PATH aggiornato." -ForegroundColor Green
