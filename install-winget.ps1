# Installa le app che restano su winget (winget-packages.json).
# Esegui dalla cartella del repo (alcuni installer chiederanno l'amministratore con una finestra: clicca Sì):
#   powershell -ExecutionPolicy Bypass -File .\install-winget.ps1
winget import -i "$PSScriptRoot\winget-packages.json" --accept-package-agreements --accept-source-agreements --ignore-unavailable
# PDF24 è una web app di Chrome (pdf24.org -> Installa app), Drawboard PDF e Docker Desktop arrivano dallo Store (msstore).
# Ubuntu: wsl --install -d Ubuntu
