# Riordino completo del menu Start (utente + tutti gli utenti). Si può rilanciare quando vuoi, ad es. dopo "scoop update *".
# Uso consigliato (PowerShell COME AMMINISTRATORE, per sistemare anche la parte "tutti gli utenti"):
#   powershell -ExecutionPolicy Bypass -File .\menu-start.ps1
# Senza amministratore sistema solo la parte del tuo utente.
# Opzione: -Prova  -> mostra cosa farebbe senza toccare nulla.
#
# Cosa fa:
#  1) app principali nella cartella principale, sottocartelle solo per strumenti di un'app madre (KiCad, Git, Zen, 7-Zip, Node.js, ...)
#  2) toglie i doppioni e i collegamenti ROTTI (programma non più esistente)
#  3) cancella le cartelle VUOTE (anche annidate), tranne quelle di sistema
# Niente viene cancellato definitivamente: i collegamenti tolti vanno in C:\pc-setup\backup\start-menu-rimossi.
param([switch]$Prova)

$U   = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
$A   = 'C:\ProgramData\Microsoft\Windows\Start Menu\Programs'
$BIN = 'C:\pc-setup\backup\start-menu-rimossi'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
# Cartelle di sistema che non tocco mai (né svuoto né cancello)
$SISTEMA = 'Startup','Esecuzione automatica','Accessibility','Accessibilità','Accessories','Accessori','Administrative Tools','Strumenti di amministrazione','System Tools','Strumenti di sistema','Utilità di sistema','Windows PowerShell','Windows Tools','Maintenance'
if (-not $Prova) { New-Item -ItemType Directory -Force $BIN | Out-Null }
$sh = New-Object -ComObject WScript.Shell
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Test-Writable($root) { return ($root -eq $U) -or $admin }
function Move-Lnk($from, $toDir, $newName) {
  if (-not (Test-Path -LiteralPath $from)) { return }
  $name = if ($newName) { $newName } else { Split-Path $from -Leaf }
  $dest = Join-Path $toDir $name
  if ($from -eq $dest) { return }
  "  SPOSTO  $from  ->  $dest"
  if ($Prova) { return }
  New-Item -ItemType Directory -Force $toDir | Out-Null
  if (Test-Path -LiteralPath $dest) { Move-Item -LiteralPath $dest (Join-Path $BIN "$stamp`_$name") -Force }
  Move-Item -LiteralPath $from $dest -Force
}
function Remove-Lnk($path, $why) {
  if (-not (Test-Path -LiteralPath $path)) { return }
  "  TOLGO   $path  ($why)"
  if (-not $Prova) { Move-Item -LiteralPath $path (Join-Path $BIN ("$stamp`_" + (Split-Path $path -Leaf))) -Force }
}

"=== 1) Riordino (utente)"
$S = "$U\Scoop Apps"
foreach ($n in 'Arduino IDE','Bulk Crap Uninstaller','GIMP','GitHub Desktop','LocalSend','Notion','Obsidian','Saturn PCB Toolkit','Visual Studio Code','Zen Browser','KiCad') { Move-Lnk "$S\$n.lnk" $U }
foreach ($n in 'Calculator Tools','Drawing Sheet Editor','Gerber Viewer','Image Converter','KiCad Command Prompt','PCB Editor','Schematic Editor') { Move-Lnk "$S\$n.lnk" "$U\KiCad" }
Move-Lnk "$S\7-Zip\7-Zip File Manager.lnk" $U '7-Zip.lnk'
Move-Lnk "$S\7-Zip\7-Zip Help.lnk" "$U\7-Zip"
foreach ($n in 'Git Bash','Git CMD','Git GUI') { Move-Lnk "$S\Git\$n.lnk" "$U\Git" }
Move-Lnk "$S\Zen Browser Profile Manager.lnk" "$U\Zen Browser"
Move-Lnk "$U\{-brand-shortcut-name} Private Browsing.lnk" "$U\Zen Browser" 'Zen Private Browsing.lnk'
Remove-Lnk "$U\Zen.lnk" 'doppione di Zen Browser'
Move-Lnk "$U\Antigravity IDE\Antigravity IDE.lnk" $U
Move-Lnk "$U\PowerToys (Preview)\PowerToys (Preview).lnk" $U 'PowerToys.lnk'
Remove-Lnk "$U\Steam\Steam.lnk" 'doppione (Steam è già per tutti gli utenti)'
# Qualsiasi altra app rimasta in "Scoop Apps" (es. installata in futuro) -> cartella principale
if (Test-Path $S) { Get-ChildItem $S -File -Filter *.lnk | ForEach-Object { Move-Lnk $_.FullName $U } }

if ($admin) {
  "=== 1b) Riordino (tutti gli utenti)"
  Remove-Lnk "$A\MATLAB R2026a\MATLAB R2026a.lnk" 'doppione di MATLAB'
  Remove-Lnk "$A\PDFgear\PDFgear.lnk" 'doppione di PDFgear'
  Move-Lnk "$A\Node.js\Node.js.lnk" $A
  Move-Lnk "$A\Oracle VirtualBox\Oracle VirtualBox.lnk" $A
  Move-Lnk "$A\Steam\Steam.lnk" $A
  Move-Lnk "$A\Canon Utilities\IJ Printer Assistant Tool\IJ Printer Assistant Tool.lnk" "$A\Canon Utilities"
  Move-Lnk "$A\Canon Utilities\Scan Utility\Scan Utility.lnk" "$A\Canon Utilities"
} else { "=== (non amministratore: salto la parte 'tutti gli utenti')" }

"=== 2) Collegamenti rotti"
foreach ($root in $U, $A) {
  if (-not (Test-Writable $root)) { continue }
  Get-ChildItem $root -Recurse -File -Filter *.lnk -ErrorAction SilentlyContinue |
    Where-Object { $rel = $_.FullName.Substring($root.Length + 1); -not ($SISTEMA | Where-Object { $rel -like "$_\*" }) } |
    ForEach-Object {
      $t = $sh.CreateShortcut($_.FullName).TargetPath
      # salto i collegamenti speciali senza percorso (Esplora file, Pannello di controllo, ...)
      if ($t -and $t -match '^[A-Za-z]:\\' -and -not (Test-Path -LiteralPath $t)) { Remove-Lnk $_.FullName "rotto: $t non esiste" }
    }
}

"=== 3) Cartelle vuote"
foreach ($root in $U, $A) {
  if (-not (Test-Writable $root)) { continue }
  # dalla più profonda alla meno profonda, così si eliminano anche cartelle che contengono solo cartelle vuote
  Get-ChildItem $root -Recurse -Directory -Force -ErrorAction SilentlyContinue |
    Sort-Object { $_.FullName.Length } -Descending |
    ForEach-Object {
      $rel = $_.FullName.Substring($root.Length + 1)
      if ($SISTEMA | Where-Object { $rel -eq $_ -or $rel -like "$_\*" }) { return }
      $files = Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' }
      if (-not $files) {
        "  CANCELLO cartella vuota: $($_.FullName)"
        if (-not $Prova) { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Continue }
      }
    }
}
if ($Prova) { "=== PROVA: non ho modificato nulla." } else { "=== Fatto. Collegamenti tolti in: $BIN" }
