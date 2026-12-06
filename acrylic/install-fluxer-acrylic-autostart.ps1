<#  install-fluxer-acrylic-autostart.ps1
    Adds a Startup-folder shortcut that runs fluxer-acrylic-watch.ps1
    hidden at every logon, and starts it right now.
      Install:    powershell -ExecutionPolicy Bypass -File .\install-fluxer-acrylic-autostart.ps1
      Light mode: ... -File .\install-fluxer-acrylic-autostart.ps1 -Light -Tint 60
      Remove:     ... -File .\install-fluxer-acrylic-autostart.ps1 -Uninstall
#>
param([switch]$Uninstall, [switch]$Light, [ValidateRange(0,255)][int]$Tint = 40)
$watch = Join-Path $PSScriptRoot 'fluxer-acrylic-watch.ps1'
$lnk   = Join-Path ([Environment]::GetFolderPath('Startup')) 'Fluxer ARGUS acrylic.lnk'

# stop any watcher already running
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*fluxer-acrylic-watch.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

if ($Uninstall) {
    Remove-Item $lnk -ErrorAction SilentlyContinue
    Write-Host 'Removed: Fluxer acrylic no longer starts at logon (watcher stopped).' -ForegroundColor Magenta
    exit 0
}

$args2 = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$watch`""
if ($Light) { $args2 += " -Light -Tint $Tint" }
$sh = New-Object -ComObject WScript.Shell
$s = $sh.CreateShortcut($lnk)
$s.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$s.Arguments = $args2
$s.WorkingDirectory = $PSScriptRoot
$s.WindowStyle = 7
$s.Description = 'Keeps ARGUS acrylic on Fluxer'
$s.Save()
Start-Process "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $args2 -WindowStyle Hidden
Write-Host "Installed: $lnk" -ForegroundColor Magenta
Write-Host 'Watcher running now; it re-applies acrylic every time Fluxer starts.' -ForegroundColor Magenta
